import 'package:flutter/material.dart';

import '../models/list_node.dart';
import 'add_item_screen.dart';

class ListScreen extends StatefulWidget {
  final ListNode list;
  final VoidCallback onChanged;

  const ListScreen({super.key, required this.list, required this.onChanged});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  void addItem() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemScreen(
          parent: widget.list,
          onCreated: (node) {
            setState(() {
              widget.list.children.add(node);
            });

            widget.onChanged();
          },
        ),
      ),
    );
  }

  void openList(ListNode node) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListScreen(
          list: node,
          onChanged: () {
            setState(() {});
            widget.onChanged();
          },
        ),
      ),
    );
  }

  void toggleItem(ListNode node) {
    setState(() {
      node.completed = !node.completed;
    });

    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.list;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${list.icon ?? '📋'}  ${list.name}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addItem,
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              '${list.completedItems} di ${list.totalItems} completati',
              style: const TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: list.children.isEmpty
                  ? const Center(
                      child: Text(
                        'Questa lista è vuota.\nPremi + per aggiungere qualcosa.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, height: 1.5),
                      ),
                    )
                  : ListView.separated(
                      itemCount: list.children.length,

                      separatorBuilder: (_, __) =>
                          const Divider(color: Colors.white10, height: 1),

                      itemBuilder: (context, index) {
                        final node = list.children[index];

                        if (node.type == NodeType.list) {
                          return _SubListTile(
                            node: node,
                            onTap: () => openList(node),
                          );
                        }

                        return _ItemTile(
                          node: node,
                          onChanged: () => toggleItem(node),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubListTile extends StatelessWidget {
  final ListNode node;
  final VoidCallback onTap;

  const _SubListTile({required this.node, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),

      leading: Container(
        width: 46,
        height: 46,

        decoration: BoxDecoration(
          color: const Color(0xFFC9A227).withOpacity(0.12),
          borderRadius: BorderRadius.circular(13),
        ),

        child: Center(
          child: Text(node.icon ?? '📋', style: const TextStyle(fontSize: 23)),
        ),
      ),

      title: Text(
        node.name,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),

      subtitle: Text(
        '${node.completedItems}/${node.totalItems}',
        style: const TextStyle(color: Colors.white38, fontSize: 12),
      ),

      trailing: const Icon(Icons.chevron_right, color: Color(0xFFC9A227)),

      onTap: onTap,
    );
  }
}

class _ItemTile extends StatelessWidget {
  final ListNode node;
  final VoidCallback onChanged;

  const _ItemTile({required this.node, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),

      leading: GestureDetector(
        onTap: onChanged,

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          width: 25,
          height: 25,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),

            border: Border.all(
              color: node.completed ? const Color(0xFFC9A227) : Colors.white38,
              width: 1.5,
            ),

            color: node.completed
                ? const Color(0xFFC9A227)
                : Colors.transparent,
          ),

          child: node.completed
              ? const Icon(Icons.check, size: 17, color: Colors.black)
              : null,
        ),
      ),

      title: Text(
        node.name,
        style: TextStyle(
          fontSize: 16,

          color: node.completed ? Colors.white38 : Colors.white,

          decoration: node.completed ? TextDecoration.lineThrough : null,

          decorationColor: const Color(0xFFC9A227),
        ),
      ),
    );
  }
}
