enum NodeType { list, item }

class ListNode {
  final String id;
  String name;
  NodeType type;
  bool completed;
  String? icon;
  List<ListNode> children;

  ListNode({
    required this.id,
    required this.name,
    required this.type,
    this.completed = false,
    this.icon,
    List<ListNode>? children,
  }) : children = children ?? [];

  int get totalItems {
    if (type == NodeType.item) return 1;

    return children.fold(0, (total, child) => total + child.totalItems);
  }

  int get completedItems {
    if (type == NodeType.item) {
      return completed ? 1 : 0;
    }

    return children.fold(0, (total, child) => total + child.completedItems);
  }

  double get progress {
    if (totalItems == 0) return 0;
    return completedItems / totalItems;
  }
}
