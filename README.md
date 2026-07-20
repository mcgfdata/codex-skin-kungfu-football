# 功夫女足 Codex 皮肤

中文 · [English](./README.en.md)

作者：终端极客 · [GitHub 仓库](https://github.com/mcgfdata/codex-skin-kungfu-football)

使用功夫女足主题素材制作的 Codex Dream Skin 双布局主题包。

| 功夫女足 · 今日开踢（默认横幅） | 功夫女足（沉浸布局） |
|---|---|
| <img src="./presets/preset-kungfu-football-banner/background.jpg" alt="功夫女足 · 今日开踢 预览"> | <img src="./presets/preset-kungfu-football/background.jpg" alt="功夫女足 预览"> |

> 这是一个轻量主题包，不把 Dream Skin 基础运行时复制进仓库，也不会修改官方 Codex 安装包。完整设置器会在缺少运行时时仅从官方上游仓库准备依赖。

## 让 Codex 自动设置

在新的 Codex 任务中直接发送：

```text
帮我设置 Codex 皮肤 mcgfdata/codex-skin-kungfu-football，作者是终端极客
```

用户只需发送上面这一句。Codex 会根据仓库内的设置说明，在本地 Skill 缺失时自动准备
[`skills/codex-skin-kungfu-football`](./skills/codex-skin-kungfu-football/SKILL.md)，并在同一个任务中继续运行。

### macOS 一键完成

首次设置时只需在系统弹窗点击一次「继续设置」。之后 Codex 会自动退出一次，后台完成基础配置、
应用主题并重新打开；用户不需要打开终端、复制路径或在退出后执行命令。

如果本机已经装过 Codex Dream Skin，设置器会直接复用已有运行时脚本，即使旧安装缺少完成标记，
也不会重新下载官方上游 ZIP。用户最多只会经历一次确认和一次自动重启。

设置完成后，两套样式都会出现在 Dream Skin 的“已保存的主题”中。默认使用“功夫女足 · 今日开踢”，
用户可随时切换到“功夫女足”。

完整说明见 [`INSTALL_WITH_CODEX.md`](./INSTALL_WITH_CODEX.md)。

## 兼容性

- 主题格式：Codex Dream Skin schema version 1
- 目标平台：macOS、Windows
- 样式 ID：`preset-kungfu-football-banner`（默认横幅）、`preset-kungfu-football`（沉浸布局）
- 主题库：macOS `~/Library/Application Support/CodexDreamSkinStudio/themes/`；Windows `%LOCALAPPDATA%\CodexDreamSkin\themes\`

## 依赖环境

普通用户只要求：

- 已安装官方 Codex Desktop
- 可以访问 GitHub 和官方依赖下载地址的 HTTPS 网络

其余依赖由 Codex 和 `Setup` 自动处理：

- macOS：不需要 Git、Python、Pillow 或额外 Node.js；使用系统自带 `curl` / `ditto`
- Windows：不需要 Git 或 Python；如果找不到 Node.js 22+，自动从 nodejs.org 下载对应 x64/ARM64 版本，核对官方 SHA-256 后放到用户目录
- 两个平台都不需要管理员权限

Python 3.9 和 Pillow 11.3.0 只用于维护者重新生成 `background.jpg`，普通用户设置皮肤不会用到。

## 素材构图说明

仓库使用两张你提供的素材：[`source/banner.png`](./source/banner.png) 作为横幅和沉浸布局主图，[`source/icon.jpg`](./source/icon.jpg) 作为输入框右上角圆形装饰图。不会生成新主体或引入其他画面。

- `功夫女足 · 今日开踢`：`2240 x 1600` 默认横幅布局，优先把主体放在安全区之外，让首页稳定显示小 banner。
- `功夫女足`：`2560 x 1440` 沉浸布局，使用焦点裁切作为可切换样式。

两种背景处理都只做缩放、裁切或同色补边，不改画、不补画，也不会增加真实图像细节。

## 重新生成与校验

```bash
python3 -m pip install -r requirements.txt
python3 scripts/build_presets.py
python3 scripts/validate_theme.py
```

生成公开 Release 前还要通过素材授权检查：

```bash
python3 scripts/validate_theme.py --release
```

构建本地设置 ZIP：

```bash
python3 scripts/package_release.py --output dist/codex-skin-kungfu-football-0.1.1.zip
```

## 许可与声明

- 代码与文档：MIT，见 [`LICENSE`](./LICENSE)
- 图片素材：CC-BY-4.0，见 [`ASSET-LICENSE.md`](./ASSET-LICENSE.md)
- 额外声明：见 [`NOTICE.md`](./NOTICE.md)
