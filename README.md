# 观我

[![CI](https://github.com/EriconYu/the-truth-of-world/actions/workflows/ci.yml/badge.svg)](https://github.com/EriconYu/the-truth-of-world/actions/workflows/ci.yml)

一个以中国传统时空观描绘“人”的 Flutter 原型。它把人理解为祖脉、家门、关系、时序与个人选择持续交汇和生成的过程。

> 我还不知道它最后会成为怎样的产品。我只是在持续思考“人应该怎样被理解”，再让这些尚未完成的想法先长成可以运行、可以质疑的东西。

它以四柱作为出生时空截面，但不把人压缩为吉凶或性格标签。当前版本会呈现：

- 由天干、藏干与月令采样形成的五行关系场
- 年、月、日、时四个位置中的祖脉、家门、自身、子息与归宿
- 天、地、人三层结构
- 当年干支进入本命后形成的合、冲、害关系
- 简中、繁中、英文、法文、德文、韩文、日文七种观看语言
- 记录人和具体 AI 如何共同改变作品的公开演化时间线

历法计算由仓库内置的 [tyme4dart](https://github.com/6tail/tyme4dart) 提供，出生信息只在本地处理。

## 项目边界

“观我”呈现的是一种结构观察，不提供确定的吉凶判断、性格诊断或人生处方。历法事实、可视化采样和哲学解释是三个不同层次；人的经历、环境与选择始终不能被一张图替代。

当前版本没有服务端，出生日期和时间不会被上传或保存。Web 字体、图标与 CanvasKit 均随构建产物本地提供，不请求 Google CDN。任何改变这些边界的功能，都应先经过明确的隐私讨论。

## 思想入口

[《观我手记》总目录](docs/总目录.md)收录绪论、历次对话与公众号文章。下载到本地后，可以从[排版目录](docs/总目录.html)进入各篇，分别复制标题、摘要与正文。

- [《我还不知道答案，但我想先把问题留下来》](docs/原始记录/002-2026-08-29-我还不知道答案但我想先把问题留下来.md)：为什么开始，以及一个人与 AI 如何共同把思考变成实现
- [《观我：产品哲学与命象模型》](docs/原始记录/003-2026-08-29-观我产品哲学与命象模型.md)：四柱的代际含义、如何超脱线性时间，以及产品应该怎样表达这套世界观
- [《命象镜头：八字、紫微与结构化的人》](docs/原始记录/004-2026-09-01-命象镜头与结构化的人.md)：为什么 iztro 只是紫微坐标输入，以及八字、紫微如何进入同一个人生模型
- [《共创演化记录》](docs/原始记录/005-2026-08-29-共创演化记录.md)：原始问题、理解转向、参与模型、产品结果与代码提交

## 项目结构

- `lib/`：命象数据模型、本地化、关系场绘制与界面
- `test/`：核心计算与移动端交互测试
- `docs/`：项目起源、产品哲学和共创演化
- `lib/life_model.dart`：跨八字、紫微镜头的结构化人生模型
- `third_party/tyme/`：固定版本的八字历法计算依赖
- `third_party/dart_iztro/`：固定提交的紫微斗数计算依赖
- `web/`：Web 壳层、PWA 配置和品牌图标

## 开发

需要先安装 Flutter，并确保 `flutter` 已加入 `PATH`。仓库命令默认使用 Flutter 中国社区镜像 `pub.flutter-io.cn` 与 `storage.flutter-io.cn`，不依赖 Google 托管地址；已有同名环境变量时会尊重用户配置。

macOS / Linux 使用 Make，直接执行 `make` 会显示帮助：

```bash
make
make run
make build
make check
```

Windows PowerShell：

```powershell
.\scripts\guanwo.ps1
.\scripts\guanwo.ps1 run
.\scripts\guanwo.ps1 build
.\scripts\guanwo.ps1 check
```

Windows CMD：

```bat
scripts\guanwo.cmd
scripts\guanwo.cmd run
scripts\guanwo.cmd build
scripts\guanwo.cmd check
```

`build` 的 Web 产物位于 `build/web`。`check` 会统一检查格式、静态分析和测试；另外还提供 `get`、`format`、`analyze`、`test` 和 `clean` 命令。

## 参与与授权

提交代码、设计、翻译或思想讨论前，请阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。安全问题请按 [SECURITY.md](SECURITY.md) 私密报告。

项目原创代码和内容采用 [MIT License](LICENSE)。内置字体与历法库保留各自许可证，详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
