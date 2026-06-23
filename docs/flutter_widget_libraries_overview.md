# Flutter Widget 库总览（面试准备版）

> 面向面试：搞清楚"Flutter 有哪些可用的组件库、各自定位是什么、什么时候用哪个"。
> 结合本项目 `lib/enterprise/`（华东水泥员工通）说明，便于口述。

---

## 0. 一句话框架（先记住这个结构）

可用的 widget 库分两层：

1. **Flutter SDK 自带库** —— 随 SDK 安装，`import 'package:flutter/xxx.dart'`，**零额外依赖**。
2. **第三方库（pub.dev）** —— 需要写进 `pubspec.yaml` 才能用。

面试时先抛出这个两层结构，再分别举例，会显得很有条理。

---

## 1. Flutter SDK 自带库

这些都通过 `package:flutter/...` 引入，不用加依赖。

| 库 | import | 定位 | 常见成员 |
|---|---|---|---|
| **Material** | `material.dart` | Android / Google Material Design 风格 | `MaterialApp`、`Scaffold`、`AppBar`、`Card`、`FilledButton` |
| **Cupertino** | `cupertino.dart` | iOS 风格 | `CupertinoApp`、`CupertinoButton`、`CupertinoNavigationBar` |
| **Widgets** | `widgets.dart` | 无设计风格的底层组件 | `Column`、`Row`、`Text`、`Navigator`、`Stack` |
| **foundation** | `foundation.dart` | 非 UI 基础设施 | `ChangeNotifier`、`ValueNotifier`、`kDebugMode`、`compute` |
| **services** | `services.dart` | 与平台交互 | 剪贴板、`SystemChrome`、`TextInputFormatter` |
| **animation** | `animation.dart` | 动画 | `Tween`、`Curves`、`AnimationController` 相关 |
| **gestures** | `gestures.dart` | 底层手势识别 | `GestureRecognizer` |
| **rendering** | `rendering.dart` | RenderObject 层（自定义布局/绘制） | `RenderBox`、`SliverGridDelegate...` |
| **painting** | `painting.dart` | 绘制相关 | `BoxDecoration`、`TextStyle`、`EdgeInsets` |
| **semantics** | `semantics.dart` | 无障碍语义 | `SemanticsNode` |
| **scheduler** | `scheduler.dart` | 帧调度 | `SchedulerBinding`、`Ticker` |

### 三个最该记住的关系

- **Material 与 Cupertino 都建在 Widgets 之上**。`material.dart` 内部已经 re-export 了 `widgets.dart`，所以 import 了 material 后，`Column`/`Text` 这些也能直接用。
- **Material 是默认选择**。日常 99% 的 UI 只需要 `material.dart`（或 iOS 项目用 `cupertino.dart`）。
- **越往下越底层**：`rendering` / `painting` / `gestures` 一般是在做自定义组件、自定义布局时才直接打交道。

### Material vs Cupertino vs Widgets 怎么选

| 需求 | 选择 |
|---|---|
| 跨平台、Google 风格（最常见） | Material |
| 想要原生 iOS 观感 | Cupertino |
| 完全自定义视觉、不要任何现成设计语言 | 直接用 Widgets 底层组件自己拼 |
| 想一套代码按平台自动切风格 | 自己判断 + 两套组件，或用第三方 `flutter_platform_widgets` |

---

## 2. 第三方库（pub.dev，需要加依赖）

> 注意：第三方库的名称、活跃度会随时间变化。加依赖前去 [pub.dev](https://pub.dev) 看「最近更新时间、likes、pub points、是否兼容当前 Flutter 版本」。面试只需记住"有哪些类别 + 一两个代表名字"即可。

### 2.1 整套设计风格 / 平台 UI
- `flutter_platform_widgets` — 按运行平台自动切换 Material / Cupertino
- `fluent_ui` — Windows Fluent Design 风格
- `macos_ui` — macOS 桌面风格
- `forui`、`shadcn_ui` — 近年流行的现代设计风格组件集

### 2.2 功能型 UI 组件
- `cached_network_image` — 带缓存的网络图片
- `flutter_svg` — 渲染 SVG
- `table_calendar` — 日历
- `fl_chart`、`syncfusion_flutter_charts` — 图表
- `flutter_slidable` — 列表项左右滑动操作
- `infinite_scroll_pagination` — 分页 / 无限滚动列表
- `shimmer` — 骨架屏加载占位效果
- `photo_view` — 图片缩放查看

### 2.3 状态管理（不是 UI 组件，但常被一起问）
- `provider` — 官方推荐的轻量方案（`InheritedWidget` 的封装）
- `riverpod` — provider 作者的新一代方案，编译期安全
- `flutter_bloc` — BLoC / 事件驱动
- `get` (GetX) — 状态 + 路由 + 依赖注入一体

> 本项目没有用任何第三方状态管理库，而是用 SDK 自带的 `ChangeNotifier` + `InheritedNotifier` 手写了一套（见 `employee_workflow_controller.dart` / `employee_workflow_scope.dart`）。面试时这是个加分点：说明你理解 `provider` 底层原理。

---

## 3. 和本项目的关系（口述素材）

本项目 `lib/enterprise/` **只用了 3 个 SDK 自带库**：

| 库 | 用在哪 |
|---|---|
| `material.dart` | 所有页面和组件的 UI |
| `widgets.dart` | `employee_workflow_scope.dart`（`InheritedNotifier`、`BuildContext`） |
| `foundation.dart` | `employee_workflow_controller.dart`（`ChangeNotifier`） |

**没有任何第三方 UI 依赖**，所以 `pubspec.yaml` 很干净、可移植性好。

如果未来要扩展，比较自然的第三方引入点：
- 工作台指标做成可视化图表 → `fl_chart`
- 头像 / 附件加载网络图并缓存 → `cached_network_image`
- 审批列表支持左滑「通过 / 驳回」 → `flutter_slidable`
- 列表数据量大需要分页 → `infinite_scroll_pagination`

---

## 4. 面试高频问答

**Q：Flutter 有哪些 widget 库？**
先答两层结构：SDK 自带（Material / Cupertino / Widgets，以及 foundation、services 等基础库）+ pub.dev 第三方。再说明 Material 与 Cupertino 都构建在 Widgets 之上，Material 是默认且最常用的。

**Q：Material 和 Cupertino 的区别？**
Material 是 Google 的设计语言，跨平台通用；Cupertino 模拟 iOS 原生观感。两者不是互斥的，可以混用，但通常一个 App 选定一种主风格。

**Q：什么时候直接用 `widgets.dart` 的底层组件？**
当你不需要任何现成设计语言、要完全自定义视觉时；或在写通用基础组件、不想绑定 Material 主题时（本项目的 `EmployeeWorkflowScope` 就只依赖 `widgets.dart`）。

**Q：为什么你的项目不用 provider / GetX？**
因为业务规模适中，用 SDK 自带的 `ChangeNotifier` + `InheritedNotifier` 就能清晰地实现"状态变更 → 通知 → 重建"，依赖更少、原理更透明。`provider` 本质也是对 `InheritedWidget` 的封装，理解了手写版就理解了它的底层。

**Q：如何评估一个第三方库能不能用？**
看 pub.dev 上的：最近更新时间（是否仍维护）、likes / pub points、是否兼容当前 Flutter / Dart 版本、是否支持你的目标平台、license 是否合规。

---

## 5. 速记图

```
Flutter 可用 widget 库
├── SDK 自带（import 'package:flutter/...'，零依赖）
│   ├── 设计风格层
│   │   ├── material.dart    ← 默认、最常用（本项目）
│   │   └── cupertino.dart   ← iOS 风格
│   ├── 底层通用：widgets.dart（Column/Row/Text/Navigator）
│   └── 基础设施：foundation / services / animation / gestures
│                 / rendering / painting / semantics / scheduler
│
└── 第三方（pub.dev，写进 pubspec.yaml）
    ├── 设计风格：fluent_ui / macos_ui / forui / flutter_platform_widgets
    ├── 功能组件：fl_chart / cached_network_image / flutter_slidable / shimmer ...
    └── 状态管理：provider / riverpod / flutter_bloc / get
```
