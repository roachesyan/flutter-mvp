# 文档索引（华东水泥员工通 / flutter-mvp）

这里汇总了项目的学习与参考文档，配合 `lib/enterprise/` 的企业员工移动端示例阅读。

## 概念与原理

- [Widget 是不可变配置：审批状态驱动 UI 的完整流程](./widget_immutable_state_flow.md)
  以「审批中 → 已通过」为例，讲清 Widget / Element / RenderObject 三棵树，
  以及"改数据 + `notifyListeners()` → 框架重建"的声明式更新链路，含 Mermaid 时序图与数据流图。

- [Flutter 状态管理入门到面试](./flutter_state_management_guide.md)
  从"什么是状态"讲起：局部状态(`setState`) vs 共享状态，本项目的
  `ChangeNotifier` + `InheritedNotifier` 方案、分层架构、完整数据流，
  以及 provider/riverpod/bloc/getx 横向对比和面试高频问答。

## 组件参考

- [本项目用到的 Flutter 标准组件清单](./flutter_standard_widgets_in_project.md)
  从 `lib/enterprise/` 真实代码扫出的标准组件，按 8 类分组并标注使用位置；
  附"如何判断是否标准组件"的速查表与官方文档链接。

- [Flutter Widget 库总览（面试准备版）](./flutter_widget_libraries_overview.md)
  讲清"还有哪些 widget 库可用"：SDK 自带库（Material / Cupertino / Widgets / foundation…）
  与 pub.dev 第三方库（图表、网络图、滑动操作、状态管理…），含选型建议、与本项目关系和面试高频问答。

## 面试 / 复习

- [Flutter 中级面试题 30 道（企业员工移动端项目版）](./flutter_enterprise_interview_30_detailed.md)
  结合本工程示例的口述答案，覆盖声明式 UI、三棵树、状态管理、表单校验、分层架构等。

---

## 阅读建议路线

1. 先看 [标准组件清单](./flutter_standard_widgets_in_project.md)，建立"项目用了哪些官方组件"的全貌。
2. 再读 [Widget 不可变配置与状态流](./widget_immutable_state_flow.md)，理解状态如何驱动 UI 更新。
3. 最后用 [面试题 30 道](./flutter_enterprise_interview_30_detailed.md) 做串讲与自测。

## 相关源码位置

- 应用根与主题：`lib/enterprise/app/cement_employee_app.dart`
- 页面骨架与导航：`lib/enterprise/screens/employee_shell.dart`
- 业务状态：`lib/enterprise/state/employee_workflow_controller.dart`、`employee_workflow_scope.dart`
- 数据模型：`lib/enterprise/models/employee_models.dart`
- 业务组件：`lib/enterprise/widgets/`（`StatusBadge`、`WorkflowTaskCard`、`MetricCard` 等）
