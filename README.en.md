# 功夫女足 Codex 皮肤

[中文](./README.md) · English

Author: 终端极客 · [GitHub repository](https://github.com/mcgfdata/codex-skin-kungfu-football)

A two-layout Codex Dream Skin theme package inspired by kungfu football energy.

This repository packages two selectable Codex Dream Skin layouts from the provided
`source/banner.png`, plus the provided `source/icon.jpg` for the composer ornament.

## Ask Codex

Send this in a new Codex task:

```text
帮我设置 Codex 皮肤 mcgfdata/codex-skin-kungfu-football，作者是终端极客
```

The repository includes a Codex Skill under `skills/codex-skin-kungfu-football` so a fresh
task can bootstrap the full workflow from GitHub, save both layouts, and apply the
default layout when the base Dream Skin runtime is ready.

On macOS, the setup reuses an existing Codex Dream Skin runtime when the runtime scripts
are present, even if an older install is missing its completion marker. In the common
case, the user only confirms once and Codex restarts once automatically.

Regular users do not need Git, Python, Pillow, or administrator access. Python and
Pillow are only required by maintainers who regenerate the preset images.
