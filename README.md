# 小匣

一个本地优先的工具箱 App（Flutter）。没有广告、没有推送、不常驻后台，文件只在本机处理。

## 运行

本项目只包含 Dart 代码和依赖声明，平台目录（android / ios）需要用 Flutter 生成：

```bash
cd xiaoxia_app
flutter create --org com.example --project-name xiaoxia .
flutter pub get
flutter run
```

`flutter create .` 不会覆盖已有的 `lib/` 和 `pubspec.yaml`。需要 Flutter 3.27 或更新版本。

## 平台权限

- **iOS**：在 `ios/Runner/Info.plist` 里加入
  `NSPhotoLibraryUsageDescription`，例如“用于选择要处理的图片”。
  图片类工具（九宫格切图、取色器、图片压缩）要用到相册。
- **Android**：选图用系统相册选择器，一般不需要额外权限。
  分享结果用 share_plus，经系统分享面板，不需要存储权限。

## 目录

```
lib/
  main.dart            入口、主题
  core/
    tool.dart          Tool 模型与分类
    registry.dart      工具注册表（新增工具只改这里）
    favorites.dart     收藏（shared_preferences）
    widgets.dart       共用控件与配色
  home/                首页（列表、搜索、分类）、收藏、设置、工具外壳
  tools/               22 个工具，每个一个文件
```

## 新增一个工具

1. 在 `lib/tools/` 里新建一个页面 Widget。
2. 在 `lib/core/registry.dart` 的 `allTools` 里加一项 `Tool(...)`。

首页、搜索、分类、收藏都会自动带上它。

## 已实现的工具

文本：字数统计、大小写转换、金额大写、编码解码、文本整理
计算：计算器、单位换算、进制转换、时间戳转换、日期计算、房贷计算
生活：随机抽签、番茄钟、计分牌、密码生成、秒表、纪念日、骰子与硬币
图像：二维码生成、九宫格切图、取色器、图片压缩

## 已知限制

- 番茄钟没有后台服务，App 退到后台后计时可能暂停（有意的取舍，保持“不常驻后台”）。
- 九宫格切图和图片压缩输出为 JPEG，带透明背景的图片可能出现黑底。
- 图片压缩用纯 Dart 实现，超大图片会花几秒钟。
