#!/usr/bin/env python3

# TODO: this was AI generated. Currently it works, but it is surely not the cleanest solution.

import argparse
import errno
import fcntl
import json
import os
import select
import subprocess
import tempfile
from datetime import datetime
from pathlib import Path


def notify(title, message):
    subprocess.run(
        ["notify-send", "--app-name=Screen Recording", title, message],
        check=False,
    )


def stop_recording(control_path):
    try:
        fd = os.open(control_path, os.O_WRONLY | os.O_NONBLOCK)
    except OSError as error:
        if error.errno in (errno.ENOENT, errno.ENXIO):
            return
        raise
    with os.fdopen(fd, "wb", buffering=0) as control:
        try:
            control.write(b"stop")
        except (BrokenPipeError, BlockingIOError):
            pass


def record(mode, control_path):
    selection = (
        ["slurp", "-d"] if mode == "region" else ["slurp", "-o", "-r", "-f", "%o"]
    )
    selected = subprocess.run(selection, capture_output=True, text=True)
    target = selected.stdout.strip()
    if selected.returncode or not target:
        return

    try:
        videos = subprocess.check_output(["xdg-user-dir", "VIDEOS"], text=True).strip()
    except (FileNotFoundError, subprocess.CalledProcessError):
        videos = ""
    directory = (Path(videos) if videos else Path.home() / "Videos") / "Recordings"
    directory.mkdir(parents=True, exist_ok=True)
    timestamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    fd, filename = tempfile.mkstemp(
        prefix=f"Sway_{timestamp}_", suffix=".mp4", dir=directory
    )
    os.close(fd)
    path = Path(filename)
    saved = False

    try:
        os.mkfifo(control_path, mode=0o600)
        # Keep both ends open so the pipe becomes readable only on a stop request.
        with os.fdopen(
            os.open(control_path, os.O_RDWR | os.O_NONBLOCK), "rb"
        ) as control:
            option = "-g" if mode == "region" else "-o"
            with subprocess.Popen(
                [
                    "wf-recorder",
                    option,
                    target,
                    "-y",
                    "-f",
                    str(path),
                    "-F",
                    "pad=ceil(iw/2)*2:ceil(ih/2)*2",
                    "-x",
                    "yuv420p",
                ],
                stdin=subprocess.DEVNULL,
            ) as recorder:
                # Poll for encoder failures even when nobody clicks Stop.
                while recorder.poll() is None:
                    if select.select([control], [], [], 0.25)[0]:
                        recorder.terminate()
                        break
                result = recorder.wait()
        control_path.unlink()

        if result or path.stat().st_size == 0:
            raise RuntimeError("wf-recorder did not produce a recording")
        saved = True
        try:
            subprocess.run(
                ["wl-copy", "--type", "text/uri-list"],
                input=f"{path.as_uri()}\r\n",
                text=True,
                check=True,
            )
        except (OSError, subprocess.SubprocessError):
            notify(
                "Recording saved", f"Could not copy the file to the clipboard.\n{path}"
            )
        else:
            notify("Recording copied to clipboard", str(path))
    finally:
        control_path.unlink(missing_ok=True)
        if not saved:
            path.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description="Control Sway screen recording")
    parser.add_argument("action", choices=["region", "output", "stop", "status"])
    action = parser.parse_args().action
    runtime = Path(os.environ["XDG_RUNTIME_DIR"])
    session = os.environ.get("WAYLAND_DISPLAY", "wayland").rsplit("/", 1)[-1]
    control_path = runtime / f"sway-record-{session}.fifo"
    lock_path = control_path.with_suffix(".lock")

    if action == "stop":
        stop_recording(control_path)
        return

    with lock_path.open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            if action == "status":
                if control_path.exists():
                    print(
                        json.dumps(
                            {
                                "text": "■ Stop recording",
                                "tooltip": "Save and copy the MP4",
                            }
                        )
                    )
            else:
                stop_recording(control_path)
            return

        if action != "status":
            control_path.unlink(missing_ok=True)
            try:
                record(action, control_path)
            except (OSError, RuntimeError, subprocess.SubprocessError) as error:
                notify("Screen recording failed", str(error))
                raise SystemExit(1) from error


if __name__ == "__main__":
    main()
