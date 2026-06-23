# Widget 是不可变配置：审批状态驱动 UI 的完整流程

> 以本项目的「审批中心」为例，讲清楚为什么我们**不去手动改某个标签**，而是
> **改数据 + `notifyListeners()`**，然后让 `StatusBadge` 自动显示「已通过」。

---

## 1. 一句话结论

在 Flutter 里，`StatusBadge`、`WorkflowTaskCard` 这些 Widget 只是一份**描述 UI 长什么样的、创建后就不能改的配置（蓝图）**。
它们不持有可变状态，也不负责"被修改"。真正可变的是 `EmployeeWorkflowController` 里的数据（`_tasks`）。

要让界面从「审批中」变成「已通过」，流程是：

```
改数据(WorkflowTask.status) → notifyListeners() → 框架重建相关 Widget → 用新数据生成新的 StatusBadge → 屏幕更新
```

UI = f(state)：**界面是状态的函数**。状态变了，就用新状态重新生成一批 Widget，而不是去"编辑"旧 Widget。

---

## 2. 三棵树：为什么"不可变"还能更新界面

| 树 | 角色 | 在本项目里对应 | 是否可变 | 生命周期 |
|----|------|----------------|---------|---------|
| **Widget** | 配置 / 蓝图 | `StatusBadge`、`WorkflowTaskCard` | 不可变，频繁重建 | 短暂 |
| **Element** | 中间管理者，连接 Widget 与 RenderObject，并持有订阅关系 | 框架内部生成 | 可变 | 较长 |
| **RenderObject** | 真正负责布局 / 绘制 | 框架内部生成 | 可变 | 较长 |

Widget 像建筑图纸，便宜、随时撕掉重画；RenderObject 像真正盖的房子，重建成本高。
每次 `build` 返回新图纸后，框架用 Element 做 diff，**只把真正变化的部分**（徽章文字 / 颜色）同步到 RenderObject。
所以"频繁重建 Widget"在 Flutter 里并不慢。

---

## 3. 本项目的关键代码（都在 `lib/enterprise/` 下）

### 3.1 数据是不可变的（`models/employee_models.dart`）

`WorkflowTask` 所有字段都是 `final`，改不了。想"改状态"只能用 `copyWith` **生成一个新对象**：

```dart
class WorkflowTask {
  final WorkflowStatus status;   // final，不可变
  final String currentNode;
  // ...

  WorkflowTask copyWith({WorkflowStatus? status, String? currentNode}) {
    return WorkflowTask(
      status: status ?? this.status,        // 没传就沿用旧值
      currentNode: currentNode ?? this.currentNode,
      // 其余字段原样拷贝
    );
  }
}

enum WorkflowStatus {
  draft('草稿'),
  pending('审批中'),
  approved('已通过'),   // ← 我们要切到这个
  rejected('已驳回');
  final String label;
}
```

### 3.2 可变状态集中在 Controller（`state/employee_workflow_controller.dart`）

真正可变的只有 `EmployeeWorkflowController`（它是 `ChangeNotifier`）里的 `_tasks` 列表：

```dart
Future<void> reviewTask(String taskId, bool approved) async {
  _isSubmitting = true;
  notifyListeners();                       // ① 先广播"提交中"，按钮置灰

  try {
    await _repository.approveTask(taskId, approved);
    _tasks = _tasks.map((task) {           // ② 用新对象替换旧任务
      if (task.id != taskId) return task;
      return task.copyWith(
        status: approved ? WorkflowStatus.approved : WorkflowStatus.rejected,
        currentNode: approved ? '流程结束' : '申请人修改',
      );
    }).toList();
  } finally {
    _isSubmitting = false;
    notifyListeners();                     // ③ 再广播一次：数据已更新
  }
}
```

注意：**变的是 `_tasks` 这个数据，不是任何 Widget。** 我们从没有去找那个旧的 `StatusBadge` 改它的文字。

### 3.3 用 InheritedNotifier 把"广播"接到 Widget 树（`state/employee_workflow_scope.dart`）

```dart
class EmployeeWorkflowScope
    extends InheritedNotifier<EmployeeWorkflowController> {
  const EmployeeWorkflowScope({
    required EmployeeWorkflowController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);        // 把 controller 当作 notifier

  static EmployeeWorkflowController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<EmployeeWorkflowScope>();
    // dependOnInheritedWidgetOfExactType = "订阅"：
    // 调用它的 Widget 会在 controller notifyListeners() 时被标记重建
    return scope!.notifier!;
  }
}
```

`InheritedNotifier` 内部已经帮我们监听了 `ChangeNotifier`：notifier 一 `notifyListeners()`，
所有通过 `.of(context)` 依赖过它的 Widget 都会被标记为 dirty，等待重建。

### 3.4 UI 只是"根据当前数据画一遍"（`screens/approval_center_screen.dart` + `widgets/`）

```dart
// ApprovalCenterScreen.build
final controller = EmployeeWorkflowScope.of(context); // ← 订阅
final approvals = controller.pendingApprovals;         // ← 读当前数据
// ...
return WorkflowTaskCard(task: task, /* ... */);        // 用当前 task 造卡片
```

```dart
// WorkflowTaskCard.build —— 只是把 task.status 传下去
StatusBadge(status: task.status);
```

```dart
// StatusBadge.build —— 纯函数式：给什么 status 就画什么
final color = switch (status) {
  WorkflowStatus.approved => const Color(0xFF136F63), // 绿色
  // ...
};
return ... Text(status.label); // approved.label == '已通过'
```

`StatusBadge` 是 `StatelessWidget`，**没有任何内部状态**，它的输出 100% 由传入的 `status` 决定。
这正是"不可变配置"的体现：同样的输入永远画出同样的结果。

---

## 4. 流程图

### 4.1 时序图（点击「通过」后发生了什么）

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户
    participant Btn as 通过按钮(IconButton)
    participant Ctrl as EmployeeWorkflowController<br/>(ChangeNotifier)
    participant Repo as EmployeeRepository
    participant Scope as EmployeeWorkflowScope<br/>(InheritedNotifier)
    participant Screen as ApprovalCenterScreen.build
    participant Badge as StatusBadge.build
    participant RO as RenderObject(屏幕)

    U->>Btn: 点击「通过」
    Btn->>Ctrl: reviewTask(task.id, true)
    Ctrl->>Ctrl: _isSubmitting=true
    Ctrl-->>Scope: notifyListeners() ①(按钮置灰)
    Ctrl->>Repo: await approveTask(id, true)
    Repo-->>Ctrl: 成功
    Ctrl->>Ctrl: _tasks = 用 copyWith 生成<br/>status=approved 的新 WorkflowTask
    Ctrl-->>Scope: notifyListeners() ③(数据已更新)
    Scope->>Screen: 标记依赖者 dirty → 重新 build
    Screen->>Badge: 用新的 task.status(approved)<br/>创建新的 StatusBadge 配置
    Badge->>RO: 框架 diff 后只更新文字/颜色
    RO-->>U: 徽章显示「已通过」(绿色)
```

### 4.2 数据流总览（为什么"改数据"等于"改界面"）

```mermaid
flowchart TD
    A[用户操作: 点击通过] --> B[调用 controller.reviewTask]
    B --> C[修改可变状态<br/>_tasks 里替换为 status=approved 的新对象]
    C --> D[notifyListeners 广播]
    D --> E[InheritedNotifier 监听到变化]
    E --> F[所有 .of context 的依赖 Widget 标记为 dirty]
    F --> G[框架调用 build 返回全新 Widget 树<br/>StatusBadge/WorkflowTaskCard 是新实例]
    G --> H[Element 对比新旧 Widget 做 diff]
    H --> I[只把变化同步到 RenderObject<br/>文字: 审批中 -> 已通过, 颜色: 黄 -> 绿]
    I --> J[屏幕刷新完成]

    style C fill:#fde7c8,stroke:#c78f32
    style D fill:#fde7c8,stroke:#c78f32
    style G fill:#d8ece4,stroke:#136f63
    style I fill:#d8ece4,stroke:#136f63
```

---

## 5. 对比：错误做法 vs 正确做法

```mermaid
flowchart LR
    subgraph Wrong[命令式 / 错误心智模型]
      W1[拿到旧 StatusBadge] --> W2[直接改它的文字和颜色]
      W2 --> W3[Widget 是 final 改不了<br/>且和数据脱节]
    end

    subgraph Right[声明式 / Flutter 正确做法]
      R1[改 controller 里的数据] --> R2[notifyListeners]
      R2 --> R3[重建并用新数据生成新 Widget]
    end

    style Wrong fill:#fbe6e4,stroke:#b8463f
    style Right fill:#e7f0eb,stroke:#136f63
```

| | 命令式（不要这样） | 声明式（Flutter 推荐，本项目做法） |
|---|---|---|
| 改什么 | 找到具体那个标签控件，改它的 text | 改 `WorkflowTask.status` 数据 |
| 谁负责更新 UI | 你手动同步每一处显示 | 框架自动重建受影响的 Widget |
| 一致性 | 容易漏改、状态分散 | 单一数据源，界面永远 = 当前状态 |
| Widget 角色 | 被当作"可编辑的对象" | 当作"一次性、不可变的配置快照" |

---

## 6. 三个常见疑问

**Q1：每次都重建整棵树，不会很卡吗？**
不会。重建的是廉价的 Widget（配置对象），框架通过 Element diff 只把真正变化的部分写进 RenderObject。
真正昂贵的布局/绘制对象被复用，没有变化就不会重画。

**Q2：为什么要用 `copyWith` 生成新对象，而不是直接 `task.status = approved`？**
因为 `WorkflowTask` 字段都是 `final`，根本改不了（编译期就报错）。
不可变数据 + 整体替换，能让"新旧状态可对比"，也避免多处共享同一对象被偷偷改掉导致的 bug。

**Q3：`StatusBadge` 怎么"知道"要更新？**
它自己不知道，也不需要知道。是它的祖先 `ApprovalCenterScreen` 通过 `EmployeeWorkflowScope.of(context)`
订阅了 controller；controller 一广播，祖先重建，于是用新的 `task.status` 造了一个**新的** `StatusBadge`。
`StatusBadge` 永远只是被动地"按传入的 status 画一遍"。
