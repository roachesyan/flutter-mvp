# 本项目用到的 Flutter 标准组件清单

> 范围：`lib/enterprise/`（华东水泥员工通）。
> 全部来自 Flutter SDK 自带的标准库，**无需任何第三方依赖**，一行 `import 'package:flutter/material.dart';` 即可获得。
> Material 库内部已经 re-export 了 `widgets.dart`，所以 `Column`、`Row`、`Text` 等底层组件也一并可用。

## 如何判断"是不是标准组件"

| import 来源 | 含义 | 例子 |
|---|---|---|
| `package:flutter/...` | Flutter SDK 自带标准库（官方） | `material.dart`、`widgets.dart`、`foundation.dart` |
| `dart:...` | Dart 语言自带 | `dart:async`、`dart:math` |
| `package:其他名/...` | pub.dev 第三方包，需写进 `pubspec.yaml` | `provider`、`dio` |
| 相对路径 `../...` | 你自己项目里的代码 | `WorkflowTaskCard`、`StatusBadge` |

本项目目前**只**用到前两类中的标准库，业务组件都是基于它们自己封装的。

---

## 1. 应用骨架与主题

| 组件 | 作用 | 在项目中的位置 |
|---|---|---|
| `MaterialApp` | 应用根，承载路由 / 主题 / 本地化 | `app/cement_employee_app.dart` |
| `ThemeData` | 全局主题配置 | 同上 |
| `ColorScheme.fromSeed` | 由种子色生成整套配色 | 同上 |
| `AppBarTheme` | 顶栏统一样式 | 同上 |
| `InputDecorationTheme` / `OutlineInputBorder` | 输入框统一样式与边框 | 同上 |
| `Scaffold` | 单页脚手架（顶栏 / 主体 / 底栏） | 几乎每个 screen |
| `AppBar` | 页面顶栏 | 各 screen |

## 2. 导航与多页结构

| 组件 | 作用 | 位置 |
|---|---|---|
| `NavigationBar` / `NavigationDestination` | Material 3 底部导航栏及其条目 | `screens/employee_shell.dart` |
| `IndexedStack` | 保留各 Tab 页面状态、按索引切换显示 | 同上 |
| `Navigator` / `MaterialPageRoute` | 页面入栈跳转（如进入流程详情） | `dashboard_screen.dart`、`workflow_list_screen.dart`、`approval_center_screen.dart` |
| `TabController` / `TabBar` / `TabBarView` / `Tab` | 顶部标签页（出差 / 报销切换） | `screens/workflow_form_screen.dart` |
| `SingleTickerProviderStateMixin` | 为 `TabController` 提供动画 `vsync` | 同上 |

## 3. 布局类组件

| 组件 | 作用 | 位置 |
|---|---|---|
| `Column` / `Row` | 纵向 / 横向排列 | 大量使用 |
| `Expanded` / `Spacer` | 弹性占位、撑开剩余空间 | 大量使用 |
| `SizedBox` | 固定间距 / 尺寸 | 大量使用 |
| `Padding` | 内边距 | 大量使用 |
| `Center` | 居中（加载态 / 空态） | `dashboard_screen.dart` 等 |
| `Container` / `DecoratedBox` | 带背景 / 圆角 / 边框的容器 | `metric_card.dart`、`dashboard_screen.dart` 等 |
| `BoxDecoration` / `BorderRadius` / `Border` / `BorderSide` | 容器装饰、圆角、边框 | 同上 |

## 4. 列表与网格

| 组件 | 作用 | 位置 |
|---|---|---|
| `ListView` | 可滚动列表 | `dashboard_screen.dart`、`workflow_detail_screen.dart`、表单页 |
| `ListView.separated` | 带分隔的列表 | `workflow_list_screen.dart`、`approval_center_screen.dart` |
| `GridView.builder` | 按需构建的网格 | `dashboard_screen.dart`（指标卡） |
| `SliverGridDelegateWithFixedCrossAxisCount` | 固定列数的网格布局策略 | 同上 |
| `RefreshIndicator` | 下拉刷新 | `dashboard_screen.dart` |
| `NeverScrollableScrollPhysics` | 禁用内层滚动（网格嵌在 ListView 里） | 同上 |

## 5. 内容展示

| 组件 | 作用 | 位置 |
|---|---|---|
| `Text` / `TextStyle` | 文本及样式 | 大量使用 |
| `Icon` / `Icons` | 图标及内置图标集 | 大量使用 |
| `Card` | Material 卡片 | `workflow_task_card.dart` |
| `ListTile` | 标准列表行（标题 / 副标题 / 前后挂件） | `workflow_detail_screen.dart`、`profile_screen.dart` |
| `CircleAvatar` | 圆形头像 | `dashboard_screen.dart`、`profile_screen.dart` |
| `CircularProgressIndicator` | 环形加载指示器 | `dashboard_screen.dart`、表单提交中 |

## 6. 交互与输入

| 组件 | 作用 | 位置 |
|---|---|---|
| `InkWell` | 点击 + 水波纹反馈 | `workflow_task_card.dart` |
| `IconButton` | 图标按钮（刷新 / 通过 / 驳回） | `dashboard_screen.dart`、`approval_center_screen.dart` |
| `FilledButton` / `FilledButton.icon` | 实心主按钮 | 表单提交、错误重试 |
| `OutlinedButton.icon` | 描边按钮（日期选择） | `workflow_form_screen.dart` |
| `Form` / `GlobalKey<FormState>` | 表单容器与校验入口 | `workflow_form_screen.dart` |
| `TextFormField` / `InputDecoration` | 带校验的输入框 | 同上 |
| `TextEditingController` | 输入框文本控制器 | 同上 |
| `DropdownButtonFormField` / `DropdownMenuItem` | 下拉选择（费用类型） | 同上 |
| `showDatePicker` | 系统日期选择弹窗 | 同上 |
| `ScaffoldMessenger` / `SnackBar` | 底部提示条 | 表单提交成功提示 |

## 7. 状态管理与基类（来自 `widgets` / `foundation`）

| 组件 / 类 | 作用 | 位置 |
|---|---|---|
| `StatelessWidget` | 无状态组件基类 | 大多数 widget |
| `StatefulWidget` / `State` | 有状态组件基类 | `EmployeeShell`、`WorkflowListScreen`、表单页 |
| `ChangeNotifier` | 可监听的状态源（`foundation.dart`） | `state/employee_workflow_controller.dart` |
| `InheritedNotifier` | 把 `ChangeNotifier` 注入 Widget 树并驱动重建 | `state/employee_workflow_scope.dart` |
| `BuildContext` | 定位 Widget 在树中的位置、查找祖先 | 全局 |

## 8. 常用回调 / 类型别名（来自 `foundation` / `dart:ui`）

| 类型 | 含义 | 位置 |
|---|---|---|
| `VoidCallback` | 无参无返回回调 | `workflow_task_card.dart` 的 `onTap` |
| `ValueChanged<T>` | 单值回调 | `workflow_form_screen.dart` 的日期选择 |
| `IconData` | 图标数据类型 | `workflow_task_card.dart`、`dashboard_screen.dart` |

---

## 官方文档链接（常用组件速查）

> 下列链接指向 Flutter 官方 API 文档（api.flutter.dev）。整库入口见 [Flutter widget catalog](https://docs.flutter.dev/ui/widgets) 与 [Material 组件总览](https://docs.flutter.dev/ui/widgets/material)。

应用骨架与主题
- [MaterialApp](https://api.flutter.dev/flutter/material/MaterialApp-class.html)
- [ThemeData](https://api.flutter.dev/flutter/material/ThemeData-class.html) · [ColorScheme.fromSeed](https://api.flutter.dev/flutter/material/ColorScheme/ColorScheme.fromSeed.html)
- [Scaffold](https://api.flutter.dev/flutter/material/Scaffold-class.html) · [AppBar](https://api.flutter.dev/flutter/material/AppBar-class.html)

导航与多页结构
- [NavigationBar](https://api.flutter.dev/flutter/material/NavigationBar-class.html) · [NavigationDestination](https://api.flutter.dev/flutter/material/NavigationDestination-class.html)
- [IndexedStack](https://api.flutter.dev/flutter/widgets/IndexedStack-class.html)
- [Navigator](https://api.flutter.dev/flutter/widgets/Navigator-class.html) · [MaterialPageRoute](https://api.flutter.dev/flutter/material/MaterialPageRoute-class.html)
- [TabController](https://api.flutter.dev/flutter/material/TabController-class.html) · [TabBar](https://api.flutter.dev/flutter/material/TabBar-class.html) · [TabBarView](https://api.flutter.dev/flutter/material/TabBarView-class.html)

布局
- [Column](https://api.flutter.dev/flutter/widgets/Column-class.html) · [Row](https://api.flutter.dev/flutter/widgets/Row-class.html) · [Expanded](https://api.flutter.dev/flutter/widgets/Expanded-class.html) · [Spacer](https://api.flutter.dev/flutter/widgets/Spacer-class.html)
- [SizedBox](https://api.flutter.dev/flutter/widgets/SizedBox-class.html) · [Padding](https://api.flutter.dev/flutter/widgets/Padding-class.html) · [Center](https://api.flutter.dev/flutter/widgets/Center-class.html)
- [Container](https://api.flutter.dev/flutter/widgets/Container-class.html) · [DecoratedBox](https://api.flutter.dev/flutter/widgets/DecoratedBox-class.html) · [BoxDecoration](https://api.flutter.dev/flutter/painting/BoxDecoration-class.html)

列表与网格
- [ListView](https://api.flutter.dev/flutter/widgets/ListView-class.html) · [ListView.separated](https://api.flutter.dev/flutter/widgets/ListView/ListView.separated.html)
- [GridView.builder](https://api.flutter.dev/flutter/widgets/GridView/GridView.builder.html) · [SliverGridDelegateWithFixedCrossAxisCount](https://api.flutter.dev/flutter/rendering/SliverGridDelegateWithFixedCrossAxisCount-class.html)
- [RefreshIndicator](https://api.flutter.dev/flutter/material/RefreshIndicator-class.html)

内容展示
- [Text](https://api.flutter.dev/flutter/widgets/Text-class.html) · [Icon](https://api.flutter.dev/flutter/widgets/Icon-class.html) · [Icons](https://api.flutter.dev/flutter/material/Icons-class.html)
- [Card](https://api.flutter.dev/flutter/material/Card-class.html) · [ListTile](https://api.flutter.dev/flutter/material/ListTile-class.html) · [CircleAvatar](https://api.flutter.dev/flutter/material/CircleAvatar-class.html)
- [CircularProgressIndicator](https://api.flutter.dev/flutter/material/CircularProgressIndicator-class.html)

交互与输入
- [InkWell](https://api.flutter.dev/flutter/material/InkWell-class.html) · [IconButton](https://api.flutter.dev/flutter/material/IconButton-class.html) · [FilledButton](https://api.flutter.dev/flutter/material/FilledButton-class.html) · [OutlinedButton](https://api.flutter.dev/flutter/material/OutlinedButton-class.html)
- [Form](https://api.flutter.dev/flutter/widgets/Form-class.html) · [TextFormField](https://api.flutter.dev/flutter/material/TextFormField-class.html) · [TextEditingController](https://api.flutter.dev/flutter/widgets/TextEditingController-class.html) · [InputDecoration](https://api.flutter.dev/flutter/material/InputDecoration-class.html)
- [DropdownButtonFormField](https://api.flutter.dev/flutter/material/DropdownButtonFormField-class.html) · [showDatePicker](https://api.flutter.dev/flutter/material/showDatePicker.html)
- [ScaffoldMessenger](https://api.flutter.dev/flutter/material/ScaffoldMessenger-class.html) · [SnackBar](https://api.flutter.dev/flutter/material/SnackBar-class.html)

状态管理与基类
- [StatelessWidget](https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html) · [StatefulWidget](https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html) · [State](https://api.flutter.dev/flutter/widgets/State-class.html)
- [ChangeNotifier](https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html) · [InheritedNotifier](https://api.flutter.dev/flutter/widgets/InheritedNotifier-class.html) · [BuildContext](https://api.flutter.dev/flutter/widgets/BuildContext-class.html)

> 注：以上为 Flutter 官方文档链接，URL 可能随版本调整；如失效请在 [api.flutter.dev](https://api.flutter.dev) 搜索组件名。

---

## 小结

- 你引用的 `MaterialApp`、`InkWell`，以及上表所有条目，都是 **Flutter 官方标准库组件**，跟随 SDK 安装，零额外依赖。
- 项目里 `WorkflowTaskCard`、`StatusBadge`、`MetricCard`、`EnterpriseSectionTitle` 等是**你自己**用这些标准组件组合封装的业务组件。
- 想确认任意组件归属，看它的 import 来源即可（见开头判断表）。
