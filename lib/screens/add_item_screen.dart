import 'package:flutter/material.dart';

import '../models/list_node.dart';

class AddItemScreen extends StatefulWidget {
  final ListNode? parent;
  final Function(ListNode) onCreated;

  const AddItemScreen({
    super.key,
    required this.parent,
    required this.onCreated,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController controller = TextEditingController();

  NodeType type = NodeType.item;

  String selectedIcon = '📋';

  final List<String> icons = [
    '📋',
    '🧳',
    '👕',
    '👟',
    '🧴',
    '🛒',
    '🏠',
    '✈️',
    '🎒',
    '📚',
    '🍳',
    '💻',
    '🎮',
    '🏖️',
  ];

  void create() {
    final name = controller.text.trim();

    if (name.isEmpty) {
      return;
    }

    final node = ListNode(
      id: DateTime.now().millisecondsSinceEpoch.toString(),

      name: name,

      type: type,

      icon: type == NodeType.list ? selectedIcon : null,
    );

    widget.onCreated(node);

    Navigator.pop(context);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isList = type == NodeType.list;

    return Scaffold(
      appBar: AppBar(title: Text(isList ? 'Nuova lista' : 'Nuovo elemento')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'COSA VUOI CREARE?',
              style: TextStyle(
                color: Color(0xFFC9A227),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    icon: Icons.check,
                    title: 'Elemento',
                    selected: type == NodeType.item,
                    onTap: () {
                      setState(() {
                        type = NodeType.item;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _TypeButton(
                    icon: Icons.folder_outlined,
                    title: 'Lista',
                    selected: type == NodeType.list,
                    onTap: () {
                      setState(() {
                        type = NodeType.list;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            const Text(
              'NOME',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,

              decoration: InputDecoration(
                hintText: isList ? 'Es. Vestiti' : 'Es. Maglietta',
              ),
            ),

            if (isList) ...[
              const SizedBox(height: 30),

              const Text(
                'ICONA',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 15),

              Wrap(
                spacing: 10,
                runSpacing: 10,

                children: icons.map((icon) {
                  final selected = selectedIcon == icon;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIcon = icon;
                      });
                    },

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),

                      width: 52,
                      height: 52,

                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFC9A227)
                            : const Color(0xFF181818),

                        borderRadius: BorderRadius.circular(14),
                      ),

                      child: Center(
                        child: Text(icon, style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 45),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: create,

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC9A227),
                  foregroundColor: Colors.black,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                child: Text(
                  isList ? 'CREA LISTA' : 'AGGIUNGI ELEMENTO',

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),

        padding: const EdgeInsets.symmetric(vertical: 16),

        decoration: BoxDecoration(
          color: selected ? const Color(0xFFC9A227) : const Color(0xFF181818),

          borderRadius: BorderRadius.circular(14),
        ),

        child: Column(
          children: [
            Icon(icon, color: selected ? Colors.black : Colors.white54),

            const SizedBox(height: 7),

            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.black : Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
