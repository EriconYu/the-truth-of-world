# 参与“观我”

感谢你愿意把新的问题、文化理解或工程能力带进“观我”。这个项目接受代码、设计、翻译、文档和思想讨论，但所有贡献都应服务于同一个方向：帮助人观看自身与时间、关系和世界如何相互生成，而不是制造宿命结论。

## 开始之前

1. 安装 Flutter 3.38.10 或兼容版本，并确保 Dart 满足 `pubspec.yaml` 中的约束。
2. Fork 仓库并从 `main` 创建短生命周期分支。
3. 执行 `make get`，Windows 使用 `scripts\guanwo.ps1 get` 或 `scripts\guanwo.cmd get`。
4. 修改前阅读 `docs/原始记录/003-2026-08-29-观我产品哲学与命象模型.md` 和 `docs/原始记录/005-2026-08-29-共创演化记录.md`。

项目的默认依赖源与 Flutter 存储源使用 `flutter-io.cn`，确保中国大陆网络环境可以完成安装和构建。需要使用其他镜像时，可在运行命令前设置 `PUB_HOSTED_URL` 和 `FLUTTER_STORAGE_BASE_URL` 覆盖默认值。

## 设计边界

- 不把命象表述为确定的吉凶、性格诊断或人生处方。
- 区分历法事实、结构观察和解释性文本，不把三者混写成一个结论。
- 保留干支、五行等汉字作为共同的文化坐标，翻译它们的解释而不是抹去符号本身。
- 动画应表达生成、制约、时序或位置关系，而不是纯装饰。
- 出生信息必须继续留在本地处理；引入联网、存储或分析能力前必须先讨论隐私边界。
- 八字与紫微是不同观察镜头；`tyme4dart`、`dart_iztro` 等计算库必须通过 `lib/life_model.dart` 适配，不应直接决定界面或解释。
- 重要的人机共创转向应在 `docs/原始记录/005-2026-08-29-共创演化记录.md` 中记录参与者、准确模型、原话与实现结果。

## 提交前检查

macOS / Linux：

```bash
make check
make build
```

Windows PowerShell：

```powershell
.\scripts\guanwo.ps1 check
.\scripts\guanwo.ps1 build
```

Windows CMD：

```bat
scripts\guanwo.cmd check
scripts\guanwo.cmd build
```

新增行为应附带与风险相称的测试。涉及可见界面的改动，还应检查桌面与 `390×844` 移动视口，并至少抽查一种长文案语言，例如德文或法文。

## Pull Request

PR 描述应说明：问题是什么、理解发生了什么变化、具体改动、验证方式，以及是否影响产品哲学、隐私、本地化或第三方授权。保持提交聚焦，不夹带无关格式化或生成文件。

提交贡献即表示你有权提交这些内容，并同意项目按根目录 `LICENSE` 中的 MIT License 分发你的贡献。第三方内容必须同时提交原始来源与对应许可证。
