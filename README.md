# 观我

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

这个项目的两个思想入口：

- [《我还不知道答案，但我想先把问题留下来》](docs/ORIGIN_NOTE.md)：为什么开始，以及一个人与 AI 如何共同把思考变成实现
- [《观我：产品哲学与命象模型》](docs/PRODUCT_PHILOSOPHY.md)：四柱的代际含义、如何超脱线性时间，以及产品应该怎样表达这套世界观
- [《共创演化记录》](docs/EVOLUTION.md)：原始问题、理解转向、参与模型、产品结果与代码提交

## 开发

需要先安装 Flutter，并确保 `flutter` 已加入 `PATH`。

macOS / Linux 使用 Make，直接执行 `make` 会显示帮助：

```bash
make
make run
make build
```

Windows PowerShell：

```powershell
.\scripts\guanwo.ps1
.\scripts\guanwo.ps1 run
.\scripts\guanwo.ps1 build
```

Windows CMD：

```bat
scripts\guanwo.cmd
scripts\guanwo.cmd run
scripts\guanwo.cmd build
```

`build` 的 Web 产物位于 `build/web`。另外还提供 `get`、`analyze`、`test` 和 `clean` 命令。
