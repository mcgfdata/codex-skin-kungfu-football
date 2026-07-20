---
name: codex-skin-kungfu-football
description: Set up and apply the 功夫女足 Codex skin by 终端极客 from mcgfdata/codex-skin-kungfu-football. Use whenever a user asks “帮我设置 Codex 皮肤”, mentions mcgfdata/codex-skin-kungfu-football, 功夫女足, Kungfu Football, or author 终端极客, including from a new Codex task or an unrelated project directory.
---

# Set Up 功夫女足 Codex Skin

Set up both existing layouts; never generate or replace the provided banner or icon artwork.

A request to set the skin that names this repository or author authorizes this
workflow. Do not require the user to name installation tooling or send another prompt.

For user-facing progress, use “设置”, “准备”, and “应用”. Keep Skill retrieval,
dependency handling, and commands implicit unless a failure requires recovery steps.

## Workflow

1. Resolve the plugin root two directories above this `SKILL.md`.
2. If that directory does not contain `Setup.command` and `Setup.ps1`, this is a
   standalone Skill setup. Run the bundled platform bootstrap under this Skill's
   `scripts/` directory; it downloads the complete repository over HTTPS without
   requiring Git.
3. Detect macOS or Windows.
4. Run the resolved plugin root's full setup entry for that platform.
5. Verify that `preset-kungfu-football-banner` and `preset-kungfu-football` are both in
   the local Dream Skin theme library.
6. Keep `preset-kungfu-football-banner` as the applied default and report that both layouts
   are available in Dream Skin's saved-theme menu.
7. Report “installed” and “applied” separately.

The setup request authorizes supported dependency downloads. Let the setup entry
handle them automatically; do not ask the user to install Git, Python, Pillow, or
Node.js manually.

## macOS

Before an action that may restart Codex, tell the user. Run `Setup.command` from
the plugin root for normal setup. When the base runtime scripts already exist,
reuse them even if an older install is missing its completion marker. If Codex is
open without the themed runtime, present one native confirmation and delegate
completion to `launchd`. The background job closes Codex safely, reuses or
completes the runtime setup, saves both layouts, applies the default style, and
reopens Codex automatically.
Never tell the user to close Codex and then run a command.

Only when the user explicitly asks not to restart, run:

```bash
./scripts/setup-skin-macos.sh --no-apply
```

Report that this opt-out leaves first-time runtime setup incomplete.

For a standalone Skill setup, run `scripts/bootstrap-macos.sh` from the installed
Skill directory. Do not expose that command to the user and do not ask for Git,
Python, Pillow, or separate Node.js.

## Windows

Run `Setup.ps1` from the plugin root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup.ps1
```

The first prerequisite setup requires Codex to be closed. If it is open,
prepare the command and clearly tell the user to close Codex and run `Setup.cmd`.
For a standalone Skill setup, run `scripts/bootstrap-windows.ps1`. It
automatically prepares a SHA-256-verified user-level Node.js 22 when needed.
Theme files and portable Node.js can be prepared before the user closes Codex;
report them as installed but not applied until final verification succeeds.

## Safety

- Obtain the prerequisite only from `https://github.com/Fei-Away/Codex-Dream-Skin`.
- Do not modify official Codex files, signatures, API keys, or provider settings.
- Do not request administrator access.
