# Flutter 状态管理入门到面试（结合本项目）

> 写给"对 state 不太熟"的你。从最基础的概念讲起，逐步到本项目用的
> `ChangeNotifier` + `InheritedNotifier` 方案，最后给面试问答和速记。
> 全部结合 `lib/enterprise/`（华东水泥员工通）真实代码。

---

## 0. 什么是"状态（state）"

状态 = **会随时间变化、并且会影响界面长什么样的数据**。

本项目里的状态例子：
- 当前登录员工信息 `profile`
- 工作台指标 `metrics`
- 流程任务列表 `tasks`（每个任务的 `status` 会从 `pending` 变 `approved`）
- 是否正在加载 `isLoading`、是否正在提交 `isSubmitting`
- 流程列表页选中的筛选条件 `_selectedStatus`

核心心智模型一句话：

> **UI = f(state)**：界面是状态的函数。你不去手动改控件，而是改状态，让框架根据新状态重建界面。

---

## 1. 状态分两种：局部状态 vs 共享状态

这是面试最爱问的分类，也是选型的第一步。

| | 局部状态（Local / Ephemeral） | 共享状态（App / Shared） |
|---|---|---|
| 含义 | 只有一个组件自己关心 | 多个页面 / 组件都要用 |
| 存哪 | `StatefulWidget` 的 `State` 里，用 `setState` | 提到上层，用状态管理方案分发 |
| 本项目例子 | `WorkflowListScreen` 的 `_selectedStatus`（筛选）、表单页的 `TabController`、`TextEditingController` | `EmployeeWorkflowController` 里的 `tasks` / `profile` / `metrics` |

**判断口诀**：只有自己用 → 局部 `setState`；跨页面共享 → 提升到 Controller。

---

## 2. 最基础：StatefulWidget + setState

局部状态用这个就够了。本项目 `WorkflowListScreen` 的筛选条件就是典型：

```dart
class _WorkflowListScreenState extends State<WorkflowListScreen> {
  WorkflowStatus? _selectedStatus;          // 局部状态

  @override
  Widget build(BuildContext context) {
    // ...
    WorkflowStatusFilter(
      selectedStatus: _selectedStatus,
      onChanged: (status) {
        setState(() {                        // 改状态 + 通知框架重建
          _selectedStatus = status;
        });
      },
    );
  }
}
```

- `setState` 做两件事：**改变量** + **标记这个 State 需要重建**。
- 重建只发生在这个 `State` 子树，范围小、成本低。
- 注意：`setState` 只适合"这一个组件自己的状态"。如果别的页面也要用，就不该放这里。

> StatelessWidget 没有 `setState`，因为它本身不持有可变状态（如 `StatusBadge`、`MetricCard`），完全由传入参数决定显示。

---

## 3. 本项目的共享状态方案：ChangeNotifier + InheritedNotifier

跨页面共享的数据（流程列表、员工信息）不能放在某个页面的 `State` 里，否则别的页面拿不到、也无法同步刷新。本项目用 SDK 自带的两个类手写了一套，**不依赖任何第三方库**。

### 3.1 角色分工（先记这张表）

| 角色 | 类 | 来自 | 职责 |
|---|---|---|---|
| 状态容器 | `EmployeeWorkflowController` | 继承 `ChangeNotifier`（`foundation`） | 持有数据、提供业务方法、变更后 `notifyListeners()` |
| 注入器 | `EmployeeWorkflowScope` | 继承 `InheritedNotifier`（`widgets`） | 把 Controller 放进 Widget 树，供子树读取并订阅 |
| 数据来源 | `EmployeeRepository` / `MockEmployeeApi` | 普通类 | 提供数据（mock，可换成真实 HTTP） |
| 消费者 | 各 `screen` | `StatelessWidget` | `Scope.of(context)` 读状态并随其变化重建 |

### 3.2 状态容器：ChangeNotifier

```dart
class EmployeeWorkflowController extends ChangeNotifier {
  EmployeeWorkflowController(this._repository);
  final EmployeeRepository _repository;

  List<WorkflowTask> _tasks = <WorkflowTask>[];     // 私有可变状态
  bool _isLoading = false;

  List<WorkflowTask> get tasks => List.unmodifiable(_tasks); // 对外只读
  bool get isLoading => _isLoading;

  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();                 // ① 广播：开始加载（UI 显示 loading）
    try {
      final results = await Future.wait<Object>([
        _repository.loadProfile(),
        _repository.loadMetrics(),
        _repository.loadWorkflowTasks(),
      ]);
      // ...赋值 _profile / _metrics / _tasks
    } finally {
      _isLoading = false;
      notifyListeners();               // ② 广播：加载完成（UI 显示数据）
    }
  }
}
```

要点（面试常考）：
- 字段私有 `_tasks`，对外暴露**只读** getter（`List.unmodifiable`），防止外部乱改、绕过通知。
- 改完状态必须 `notifyListeners()`，否则 UI 不知道要刷新。
- 网络请求放在这里，**不放在 `build`** 里。
- 用 `Future.wait` 并发请求多个接口，缩短首屏等待。

### 3.3 注入器：InheritedNotifier

```dart
class EmployeeWorkflowScope
    extends InheritedNotifier<EmployeeWorkflowController> {
  const EmployeeWorkflowScope({
    required EmployeeWorkflowController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static EmployeeWorkflowController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<EmployeeWorkflowScope>();
    return scope!.notifier!;
  }
}
```

- `InheritedNotifier` 把一个 `Listenable`（这里是 `ChangeNotifier`）放进 Widget 树，**自动监听它**。
- 子组件调用 `.of(context)` → 内部 `dependOnInheritedWidgetOfExactType` = **登记订阅**：
  当 Controller `notifyListeners()` 时，所有订阅过的组件会被标记为 dirty 并重建。
- 这正是 `provider` 包底层做的事。理解了这版手写实现，就理解了 provider。

### 3.4 在根部挂载

```dart
// cement_employee_app.dart
return EmployeeWorkflowScope(
  controller: _controller,     // 整个 App 共享同一个 Controller
  child: MaterialApp(/* ... */),
);
```

Controller 在 `_CementEmployeeAppState` 里创建并 `dispose`，生命周期跟随 App。

### 3.5 消费状态

```dart
// 任意 screen 的 build 里
final controller = EmployeeWorkflowScope.of(context); // 读 + 订阅
final approvals = controller.pendingApprovals;         // 用派生数据

// 触发变更
onPressed: () => controller.reviewTask(task.id, true);
```

---

## 4. 一次完整的数据流（点「通过」审批）

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户
    participant S as ApprovalCenterScreen
    participant C as Controller(ChangeNotifier)
    participant R as Repository / MockApi
    participant Scope as InheritedNotifier

    U->>S: 点击「通过」
    S->>C: reviewTask(id, true)
    C->>C: _isSubmitting=true
    C-->>Scope: notifyListeners() (按钮置灰)
    C->>R: await approveTask(id, true)
    R-->>C: 成功
    C->>C: 用 copyWith 生成 status=approved 的新 task,<br/>替换 _tasks 中对应项
    C->>C: _isSubmitting=false
    C-->>Scope: notifyListeners() (数据已更新)
    Scope->>S: 订阅者标记 dirty → 重新 build
    S-->>U: StatusBadge 显示「已通过」
```

对应代码（`reviewTask`）：

```dart
Future<void> reviewTask(String taskId, bool approved) async {
  _isSubmitting = true;
  notifyListeners();
  try {
    await _repository.approveTask(taskId, approved);
    _tasks = _tasks.map((task) {
      if (task.id != taskId) return task;
      return task.copyWith(             // 不可变数据：生成新对象而非就地修改
        status: approved ? WorkflowStatus.approved : WorkflowStatus.rejected,
        currentNode: approved ? '流程结束' : '申请人修改',
      );
    }).toList();
  } finally {
    _isSubmitting = false;
    notifyListeners();
  }
}
```

> 详细的 Widget/Element/RenderObject 重建机制见 [widget_immutable_state_flow.md](./widget_immutable_state_flow.md)。

---

## 5. 分层架构：状态层在整体中的位置

```
UI 层      screens / widgets      ← 只读状态、触发方法、负责展示
  ↑ notifyListeners 重建   ↓ 调用方法
状态层     state (Controller)     ← 持有状态、编排业务、决定何时通知
  ↑ 返回数据              ↓ 调用
数据层     repositories           ← 聚合接口，给状态层稳定的业务方法
  ↑                       ↓
服务层     services (MockApi)     ← 实际数据来源（现在是 mock，可换真实 HTTP）
  ↕
模型层     models                 ← 不可变数据结构（WorkflowTask 等）
```

这套分层的好处（面试加分）：
- UI 不直接碰假数据，**把 `MockEmployeeApi` 换成真实 HTTP 实现时，UI 几乎不用改**。
- 业务逻辑集中在 Controller，页面保持轻薄、好测试。

---

## 6. 主流状态管理方案横向对比（面试必备）

| 方案 | 来源 | 特点 | 适用 |
|---|---|---|---|
| `setState` | SDK 自带 | 最简单，局部状态 | 单组件内部状态 |
| `InheritedWidget` / `InheritedNotifier` | SDK 自带 | 沿树共享，自己写样板 | 中小型、想零依赖（**本项目**） |
| `provider` | 第三方 | 对 InheritedWidget 的封装，社区主流 | 大多数项目 |
| `riverpod` | 第三方 | provider 升级版，编译期安全、不依赖 BuildContext | 中大型 |
| `flutter_bloc` | 第三方 | 事件驱动、状态可预测、易测试 | 复杂业务、团队协作 |
| `GetX` | 第三方 | 状态+路由+依赖注入一体，写法简洁 | 快速开发 |

**怎么答"为什么本项目不用 provider"**：业务规模适中，用自带的 `ChangeNotifier` + `InheritedNotifier` 就能清晰实现"变更→通知→重建"，依赖更少、原理更透明；而 provider 本质就是这套的封装，能手写说明你懂底层。

---

## 7. 面试高频问答

**Q：Flutter 里状态怎么分类？**
局部状态（只一个组件用，`setState`）和共享状态（跨组件，用状态管理方案提升到上层）。

**Q：`setState` 做了什么？**
改变量 + 把当前 `State` 标记为 dirty，框架在下一帧重建它的子树。

**Q：`ChangeNotifier` 和 `notifyListeners` 是什么？**
`ChangeNotifier` 是可被监听的状态源；改完状态调 `notifyListeners()`，所有监听者收到通知后重建。

**Q：`InheritedWidget` 解决什么问题？**
让子树高效地"按需"读取祖先提供的数据，并在数据变化时只重建依赖它的组件，避免一层层手动传参（prop drilling）。

**Q：状态应该放在哪一层？**
放在"需要它的所有组件的最近公共祖先"。只一个组件用就放它自己；多个页面用就提升到 Controller / 应用级。

**Q：为什么不在 `build` 里发请求？**
`build` 可能被频繁调用（父组件重建、依赖变化等），在里面发请求会重复触发。应放在 Controller 的方法或 `initState` 中。

**Q：怎么避免不必要的重建？**
缩小订阅范围（只让真正用到状态的子树重建）、把不变部分抽成 `const` 组件、对外暴露只读数据避免误改。

---

## 8. 速记图

```
状态管理
├── 局部状态：StatefulWidget + setState
│        例：WorkflowListScreen._selectedStatus、表单 Controller
│
└── 共享状态：提升到上层 + 分发
     ├── 本项目：ChangeNotifier(状态) + InheritedNotifier(注入) + .of(context)(订阅)
     │      数据流：UI → Controller 方法 → Repository → Api
     │              Api 返回 → 改状态 → notifyListeners → 订阅者重建
     └── 第三方：provider / riverpod / bloc / getx
                （provider ≈ 本项目这套的封装）

核心口诀：UI = f(state)。改状态，不改控件。
```
