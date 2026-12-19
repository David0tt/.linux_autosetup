> **AI-generated after a short chat** about a Sway display issue. The measurements below come from local tests run during that chat.

# Edge flicker with fractional scaling in Sway

On an Acer K272HUL (2560×1440, DP-3), the last row and rightmost column flickered during mouse movement and video playback at scale 1.4. The flicker disappeared at scale 1.

**Workaround for this resolution** — Try `swaymsg output DP-3 scale 1.341667`. This was the closest scale to 1.4 with complete coverage in our tests. Scale `1.333333` also passed and gives a 1920×1080 desktop.

## Why the edges can fall short

[Sway 1.12](https://github.com/swaywm/sway/blob/1.12/sway/config/output.c#L526-L530) rounds the requested scale to the nearest multiple of 1/120 to match the [Wayland fractional-scale protocol](https://wayland.app/protocols/fractional-scale-v1). Both `1.403508772` and `1.403508` therefore become `1.4`.

At 1.4, wlroots truncates the logical size to 1828×1028. Scaling back gives 2559.2×1439.2, which rounds to 2559×1439. The background falls one pixel short on both axes.

For each physical dimension, this model predicted the measured gap in all 484 tests. Here `float32` means rounding to single precision, and `round` rounds positive ties up.

```text
scale    = float32(round(requested_scale * 120) / 120)
logical  = floor(float32(physical / scale))
missing  = physical - round(float32(logical * scale))
```

Exact divisibility alone misclassified 90 cases. In 84, final rounding restored full coverage despite fractional dimensions. In six, floating-point precision spoiled an exact mathematical fit. For example, at 1920×1080, Sway stored 1.2 as approximately 1.200000048 and reported 1599×899 instead of 1600×900.

## What we measured

We tested all 121 scale steps from 1 to 2 on four headless outputs using Sway 1.12, wlroots 0.20.2 and Pixman. We changed solid background colors and inspected native-resolution Wayland captures. Vulkan agreed on all 71 configurations cross-checked with two colors.

| Resolution | Full coverage | Gap | Affected edges at 1.4 | At 1.5 |
|---|---:|---:|---|---|
| 1920×1080 | 26 | 95 | Both | None |
| 2560×1440 | 23 | 98 | Both | Right |
| 2880×1920 | 30 | 91 | Bottom | None |
| 3840×2160 | 35 | 86 | Both | None |

The [full measurements](./sway-scale-results.csv) list gaps of up to two pixels. Filter by resolution and `coverage = OK` to find working scales.

**Limit of the tests** — We reproduced the missing background coverage. The headless tests did not reproduce the changing noise or establish an out-of-bounds memory access. Stale pixels during redraws remain a possible explanation.

## Upstream reports and proposed fixes

[wlroots #3792](https://gitlab.freedesktop.org/wlroots/wlroots/-/issues/3792) describes cursor-dependent noise. [Sway #9116](https://github.com/swaywm/sway/issues/9116) reports moving noise on both edges, and [Sway #4174](https://github.com/swaywm/sway/issues/4174) documents the border.

At the time of the investigation, two proposals remained open. [wlroots !5171](https://gitlab.freedesktop.org/wlroots/wlroots/-/merge_requests/5171) rounds logical dimensions up and received [mixed test results](https://github.com/swaywm/sway/issues/9116#issuecomment-4521908229). [wlroots !5071](https://gitlab.freedesktop.org/wlroots/wlroots/-/merge_requests/5071) preserves fractional positions and sizes and requires [Sway #8715](https://github.com/swaywm/sway/pull/8715).

## Reproduce the results

The [test folder](tests/) contains the original scripts and raw Pixman and Vulkan measurements. From this directory, run the new wrapper with Bash. Each invocation writes to a fresh directory under `/tmp` and prints its path.

- `bash tests/run.sh replay` uses Python 3 to run [the analysis](tests/analyze.py) and [rebuild the CSV](tests/report.py) from the saved measurements. It checks for a byte-for-byte match without launching Sway.
- `bash tests/run.sh sweep` runs the [headless sessions](tests/sweep.sh) and [Wayland pixel checks](tests/sweep.py) again. It requires Linux, Sway, swaymsg, swaybg, Python 3 available as both `python` and `python3`, and working Pixman and Vulkan renderers. Run as a regular user. The analysis checks the original geometry assumptions, so a change in compositor behavior may trigger an assertion. The raw captures are summarized in each renderer's `results.csv`.

The [exploratory scripts](tests/exploratory/) document the earlier tests. Use `bash tests/run.sh color pixman` to alternate backgrounds or `bash tests/run.sh raw vulkan` to repeat the cursor experiment. The `test` probe uses jq and grim, and `native` uses wf-recorder and FFmpeg. Those two probes resampled or cropped some frames, so their pixel counts were excluded from the report.
