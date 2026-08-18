import 'package:flutter/material.dart';

import '../services/storage_service.dart';

// ============================================================
// PALETTE
// ============================================================

const Color primaryColor = Color(0xFF105666);
const Color secondaryColor = Color(0xFFD3968C);

const Color backgroundColor = Color(0xFFF7F3EE);
const Color cardColor = Color(0xFFFFFCF8);

const Color darkTextColor = Color(0xFF292522);
const Color secondaryTextColor = Color(0xFF756B65);
const Color mutedColor = Color(0xFFB2A59E);
const Color softColor = Color(0xFFD8C3B5);
const Color dividerColor = Color(0xFFE8DED7);

// ============================================================
// ICONE DISPONIBILI
// ============================================================
//
// IMPORTANTE:
// Non creare IconData dinamicamente con IconData(codePoint)
// perché in release Flutter esegue il tree-shaking delle icone.
//
// Usiamo invece esclusivamente IconData const già conosciute
// da Flutter e recuperiamo l'icona tramite il codePoint salvato.
// ============================================================

const List<IconData> availableIcons = [
  Icons.check_circle_outline,
  Icons.circle_outlined,
  Icons.star_outline,
  Icons.favorite_outline,
  Icons.bookmark_outline,

  Icons.folder_outlined,
  Icons.folder_special_outlined,
  Icons.inventory_2_outlined,

  Icons.luggage_outlined,
  Icons.flight_outlined,
  Icons.directions_car_outlined,
  Icons.map_outlined,
  Icons.hotel_outlined,
  Icons.beach_access_outlined,

  Icons.shopping_bag_outlined,
  Icons.backpack_outlined,
  Icons.work_outline,

  Icons.home_outlined,
  Icons.kitchen_outlined,
  Icons.cleaning_services_outlined,
  Icons.bed_outlined,

  Icons.person_outline,
  Icons.child_care_outlined,
  Icons.pets_outlined,

  Icons.restaurant_outlined,
  Icons.local_grocery_store_outlined,
  Icons.medication_outlined,
  Icons.school_outlined,
  Icons.sports_soccer_outlined,
  Icons.music_note_outlined,
  Icons.photo_camera_outlined,
  Icons.shopping_cart_outlined,
  Icons.card_giftcard_outlined,
];

// ============================================================
// RECUPERA ICONA
// ============================================================

IconData iconFromCodePoint(dynamic value) {
  final codePoint = (value as num?)?.toInt();

  if (codePoint == null) {
    return Icons.check_circle_outline;
  }

  for (final icon in availableIcons) {
    if (icon.codePoint == codePoint) {
      return icon;
    }
  }

  // Fallback per vecchi dati o icone non più disponibili.
  return Icons.check_circle_outline;
}

// ============================================================
// TIPI
// ============================================================

enum ListEntryType { item, list }

// ============================================================
// ELEMENTO / LISTA
// ============================================================

class ListEntry {
  String name;
  ListEntryType type;
  IconData icon;

  bool completed;

  List<ListEntry> children;

  ListEntry({
    required this.name,
    required this.type,
    required this.icon,
    this.completed = false,
    List<ListEntry>? children,
  }) : children = children ?? [];

  // ==========================================================
  // COMPLETAMENTO
  // ==========================================================

  bool get isCompleted {
    if (type == ListEntryType.item) {
      return completed;
    }

    if (children.isEmpty) {
      return false;
    }

    return children.every((child) => child.isCompleted);
  }

  // ==========================================================
  // PROGRESSO
  // ==========================================================

  int get completedCount {
    return children.where((child) => child.isCompleted).length;
  }

  int get totalCount {
    return children.length;
  }

  double get progress {
    if (children.isEmpty) {
      return 0;
    }

    return completedCount / totalCount;
  }

  // ==========================================================
  // CAMBIA COMPLETAMENTO
  // ==========================================================

  void toggleCompleted() {
    if (type == ListEntryType.item) {
      completed = !completed;
    }
  }

  // ==========================================================
  // SALVATAGGIO
  // ==========================================================

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type == ListEntryType.list ? 'list' : 'item',
      'completed': completed,
      'iconCodePoint': icon.codePoint,
      'children': children.map((child) => child.toMap()).toList(),
    };
  }

  // ==========================================================
  // CARICAMENTO
  // ==========================================================

  factory ListEntry.fromMap(Map<String, dynamic> map) {
    final childrenData = map['children'];

    return ListEntry(
      name: map['name'] as String? ?? '',
      type: map['type'] == 'list' ? ListEntryType.list : ListEntryType.item,
      completed: map['completed'] as bool? ?? false,

      // NON usiamo più IconData(...) dinamico.
      icon: iconFromCodePoint(map['iconCodePoint']),

      children: childrenData is List
          ? childrenData
                .map(
                  (child) =>
                      ListEntry.fromMap(Map<String, dynamic>.from(child)),
                )
                .toList()
          : [],
    );
  }
}

// ============================================================
// HOME
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ListEntry> lists = [];

  @override
  void initState() {
    super.initState();

    lists = StorageService.loadLists();
  }

  // ==========================================================
  // SALVA
  // ==========================================================

  Future<void> _save() async {
    await StorageService.saveLists(lists);
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            children: [
              const SizedBox(height: 35),

              // ==================================================
              // HEADER
              // ==================================================
              const Text(
                'LE MIE LISTE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 7),

              Container(
                width: 35,
                height: 2,
                decoration: BoxDecoration(
                  color: secondaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 35),

              // ==================================================
              // LISTE
              // ==================================================
              Expanded(
                child: lists.isEmpty
                    ? const _EmptyHome()
                    : _EntriesView(
                        entries: lists,
                        onOpenList: _openList,
                        onEdit: _editEntry,
                        onDelete: _deleteEntry,
                        onToggleItem: _toggleItem,
                      ),
              ),
            ],
          ),
        ),
      ),

      // ==========================================================
      // +
      // ==========================================================
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddMenu(title: 'Cosa vuoi creare?', entries: lists);
        },

        backgroundColor: secondaryColor,
        foregroundColor: Colors.white,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  // ==========================================================
  // APRI LISTA
  // ==========================================================

  void _openList(ListEntry list) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListDetailScreen(list: list, rootLists: lists),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  // ==========================================================
  // COMPLETA ELEMENTO
  // ==========================================================

  Future<void> _toggleItem(ListEntry entry) async {
    if (entry.type != ListEntryType.item) {
      return;
    }

    setState(() {
      entry.toggleCompleted();
    });

    await _save();
  }

  // ==========================================================
  // MENU CREAZIONE
  // ==========================================================

  void _showAddMenu({required String title, required List<ListEntry> entries}) {
    showModalBottomSheet(
      context: context,

      backgroundColor: secondaryColor,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const _BottomSheetHandle(),

                const SizedBox(height: 25),

                Text(
                  title,
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 22),

                _CreateOption(
                  icon: Icons.check_circle_outline,
                  title: 'Nuovo elemento',
                  subtitle: 'Aggiungi un elemento',

                  onTap: () {
                    Navigator.pop(context);

                    _createEntry(entries: entries, type: ListEntryType.item);
                  },
                ),

                const SizedBox(height: 12),

                _CreateOption(
                  icon: Icons.folder_outlined,
                  title: 'Nuova lista',
                  subtitle: 'Crea una lista dentro questa lista',

                  onTap: () {
                    Navigator.pop(context);

                    _createEntry(entries: entries, type: ListEntryType.list);
                  },
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text(
                    'Annulla',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // CREA ELEMENTO
  // ==========================================================

  void _createEntry({
    required List<ListEntry> entries,
    required ListEntryType type,
  }) {
    final controller = TextEditingController();

    IconData selectedIcon = type == ListEntryType.list
        ? Icons.folder_outlined
        : Icons.check_circle_outline;

    showDialog(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: primaryColor,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),

              title: Text(
                type == ListEntryType.list ? 'Nuova lista' : 'Nuovo elemento',

                style: const TextStyle(
                  color: secondaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,

                    style: const TextStyle(color: darkTextColor),

                    decoration: InputDecoration(
                      hintText: type == ListEntryType.list
                          ? 'Nome della lista'
                          : 'Nome dell\'elemento',

                      hintStyle: const TextStyle(color: secondaryTextColor),

                      filled: true,

                      fillColor: backgroundColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _IconSelector(
                    icon: selectedIcon,

                    onTap: () async {
                      final icon = await _showIconPicker(context, selectedIcon);

                      if (icon != null) {
                        setDialogState(() {
                          selectedIcon = icon;
                        });
                      }
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text(
                    'Annulla',
                    style: TextStyle(color: secondaryColor),
                  ),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();

                    if (name.isEmpty) {
                      return;
                    }

                    setState(() {
                      entries.add(
                        ListEntry(name: name, type: type, icon: selectedIcon),
                      );
                    });

                    await _save();

                    if (!mounted) {
                      return;
                    }

                    Navigator.pop(dialogContext);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Crea'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(controller.dispose);
  }

  // ==========================================================
  // MODIFICA
  // ==========================================================

  Future<void> _editEntry(ListEntry entry) async {
    final controller = TextEditingController(text: entry.name);

    IconData selectedIcon = entry.icon;

    await showDialog(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),

              title: const Text(
                'Modifica',

                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  TextField(
                    controller: controller,

                    textCapitalization: TextCapitalization.sentences,

                    style: const TextStyle(color: darkTextColor),

                    decoration: InputDecoration(
                      hintText: 'Nome',

                      hintStyle: const TextStyle(color: secondaryTextColor),

                      filled: true,

                      fillColor: backgroundColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _IconSelector(
                    icon: selectedIcon,

                    onTap: () async {
                      final icon = await _showIconPicker(context, selectedIcon);

                      if (icon != null) {
                        setDialogState(() {
                          selectedIcon = icon;
                        });
                      }
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text(
                    'Annulla',
                    style: TextStyle(color: secondaryColor),
                  ),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();

                    if (name.isEmpty) {
                      return;
                    }

                    setState(() {
                      entry.name = name;
                      entry.icon = selectedIcon;
                    });

                    await _save();

                    if (!mounted) {
                      return;
                    }

                    Navigator.pop(dialogContext);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }

  // ==========================================================
  // ELIMINA
  // ==========================================================

  Future<void> _deleteEntry(ListEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            'Eliminare?',

            style: TextStyle(color: primaryColor, fontWeight: FontWeight.w700),
          ),

          content: Text(
            'Vuoi eliminare "${entry.name}"?',

            style: const TextStyle(color: secondaryTextColor),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text(
                'Annulla',
                style: TextStyle(color: primaryColor),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: Colors.white,
              ),

              child: const Text('Elimina'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      lists.remove(entry);
    });

    await _save();
  }

  // ==========================================================
  // ICON PICKER
  // ==========================================================

  Future<IconData?> _showIconPicker(
    BuildContext context,
    IconData selectedIcon,
  ) {
    final icons = availableIcons;

    return showDialog<IconData>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            'Scegli un\'icona',

            style: TextStyle(color: primaryColor, fontWeight: FontWeight.w700),
          ),

          content: SizedBox(
            width: double.maxFinite,

            child: GridView.builder(
              shrinkWrap: true,

              itemCount: icons.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),

              itemBuilder: (context, index) {
                final icon = icons[index];

                final selected = icon == selectedIcon;

                return InkWell(
                  borderRadius: BorderRadius.circular(14),

                  onTap: () {
                    Navigator.pop(context, icon);
                  },

                  child: Container(
                    decoration: BoxDecoration(
                      color: selected ? secondaryColor : backgroundColor,

                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Icon(
                      icon,

                      color: selected ? Colors.white : primaryColor,

                      size: 25,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// DETTAGLIO LISTA
// ============================================================

class ListDetailScreen extends StatefulWidget {
  final ListEntry list;

  final List<ListEntry> rootLists;

  const ListDetailScreen({
    super.key,
    required this.list,
    required this.rootLists,
  });

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  // ==========================================================
  // SALVA
  // ==========================================================

  Future<void> _save() async {
    await StorageService.saveLists(widget.rootLists);
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final entries = widget.list.children;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: primaryColor,

        foregroundColor: Colors.white,

        elevation: 0,

        title: Row(
          children: [
            Icon(widget.list.icon, color: secondaryColor),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                widget.list.name,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),

      body: entries.isEmpty
          ? const _EmptyList()
          : _EntriesView(
              entries: entries,
              onOpenList: _openList,
              onEdit: _editEntry,
              onDelete: _deleteEntry,
              onToggleItem: _toggleItem,
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMenu,

        backgroundColor: secondaryColor,

        foregroundColor: Colors.white,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

        child: const Icon(Icons.add),
      ),
    );
  }

  // ==========================================================
  // APRI SOTTO-LISTA
  // ==========================================================

  void _openList(ListEntry entry) {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            ListDetailScreen(list: entry, rootLists: widget.rootLists),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  // ==========================================================
  // COMPLETA ELEMENTO
  // ==========================================================

  Future<void> _toggleItem(ListEntry entry) async {
    if (entry.type != ListEntryType.item) {
      return;
    }

    setState(() {
      entry.toggleCompleted();
    });

    await _save();
  }

  // ==========================================================
  // MENU +
  // ==========================================================

  void _showAddMenu() {
    showModalBottomSheet(
      context: context,

      backgroundColor: cardColor,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const _BottomSheetHandle(),

                const SizedBox(height: 25),

                const Text(
                  'Cosa vuoi aggiungere?',

                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 22),

                _CreateOption(
                  icon: Icons.check_circle_outline,
                  title: 'Elemento',
                  subtitle: 'Aggiungi un elemento',

                  onTap: () {
                    Navigator.pop(context);

                    _createEntry(ListEntryType.item);
                  },
                ),

                const SizedBox(height: 12),

                _CreateOption(
                  icon: Icons.folder_outlined,
                  title: 'Nuova lista',
                  subtitle: 'Crea una lista dentro questa lista',

                  onTap: () {
                    Navigator.pop(context);

                    _createEntry(ListEntryType.list);
                  },
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text(
                    'Annulla',

                    style: TextStyle(color: primaryColor),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // CREA
  // ==========================================================

  void _createEntry(ListEntryType type) {
    final controller = TextEditingController();

    IconData selectedIcon = type == ListEntryType.list
        ? Icons.folder_outlined
        : Icons.check_circle_outline;

    showDialog(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),

              title: Text(
                type == ListEntryType.list ? 'Nuova lista' : 'Nuovo elemento',

                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  TextField(
                    controller: controller,

                    autofocus: true,

                    textCapitalization: TextCapitalization.sentences,

                    style: const TextStyle(color: darkTextColor),

                    decoration: InputDecoration(
                      hintText: type == ListEntryType.list
                          ? 'Nome della lista'
                          : 'Nome dell\'elemento',

                      filled: true,

                      fillColor: backgroundColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _IconSelector(
                    icon: selectedIcon,

                    onTap: () async {
                      final icon = await _showIconPicker(context, selectedIcon);

                      if (icon != null) {
                        setDialogState(() {
                          selectedIcon = icon;
                        });
                      }
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text(
                    'Annulla',

                    style: TextStyle(color: primaryColor),
                  ),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();

                    if (name.isEmpty) {
                      return;
                    }

                    setState(() {
                      widget.list.children.add(
                        ListEntry(name: name, type: type, icon: selectedIcon),
                      );
                    });

                    await _save();

                    if (!mounted) {
                      return;
                    }

                    Navigator.pop(dialogContext);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Crea'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(controller.dispose);
  }

  // ==========================================================
  // MODIFICA
  // ==========================================================

  Future<void> _editEntry(ListEntry entry) async {
    final controller = TextEditingController(text: entry.name);

    IconData selectedIcon = entry.icon;

    await showDialog(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),

              title: const Text(
                'Modifica',

                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  TextField(
                    controller: controller,

                    textCapitalization: TextCapitalization.sentences,

                    style: const TextStyle(color: darkTextColor),

                    decoration: InputDecoration(
                      hintText: 'Nome',

                      filled: true,

                      fillColor: backgroundColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _IconSelector(
                    icon: selectedIcon,

                    onTap: () async {
                      final icon = await _showIconPicker(context, selectedIcon);

                      if (icon != null) {
                        setDialogState(() {
                          selectedIcon = icon;
                        });
                      }
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text(
                    'Annulla',

                    style: TextStyle(color: primaryColor),
                  ),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();

                    if (name.isEmpty) {
                      return;
                    }

                    setState(() {
                      entry.name = name;
                      entry.icon = selectedIcon;
                    });

                    await _save();

                    if (!mounted) {
                      return;
                    }

                    Navigator.pop(dialogContext);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }

  // ==========================================================
  // ELIMINA
  // ==========================================================

  Future<void> _deleteEntry(ListEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            'Eliminare?',

            style: TextStyle(color: primaryColor, fontWeight: FontWeight.w700),
          ),

          content: Text(
            'Vuoi eliminare "${entry.name}"?',

            style: const TextStyle(color: secondaryTextColor),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text(
                'Annulla',

                style: TextStyle(color: primaryColor),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: secondaryColor,
                foregroundColor: Colors.white,
              ),

              child: const Text('Elimina'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      widget.list.children.remove(entry);
    });

    await _save();
  }

  // ==========================================================
  // ICON PICKER
  // ==========================================================

  Future<IconData?> _showIconPicker(
    BuildContext context,
    IconData selectedIcon,
  ) {
    final icons = availableIcons;

    return showDialog<IconData>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            'Scegli un\'icona',

            style: TextStyle(color: primaryColor, fontWeight: FontWeight.w700),
          ),

          content: SizedBox(
            width: double.maxFinite,

            child: GridView.builder(
              shrinkWrap: true,

              itemCount: icons.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),

              itemBuilder: (context, index) {
                final icon = icons[index];

                final selected = icon == selectedIcon;

                return InkWell(
                  borderRadius: BorderRadius.circular(14),

                  onTap: () {
                    Navigator.pop(context, icon);
                  },

                  child: Container(
                    decoration: BoxDecoration(
                      color: selected ? secondaryColor : backgroundColor,

                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Icon(
                      icon,

                      color: selected ? Colors.white : primaryColor,

                      size: 25,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// VISTA ELEMENTI
// ============================================================

class _EntriesView extends StatelessWidget {
  final List<ListEntry> entries;

  final Function(ListEntry) onOpenList;
  final Function(ListEntry) onEdit;
  final Function(ListEntry) onDelete;
  final Function(ListEntry) onToggleItem;

  const _EntriesView({
    required this.entries,
    required this.onOpenList,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleItem,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),

      itemCount: entries.length,

      separatorBuilder: (_, __) {
        return const SizedBox(height: 12);
      },

      itemBuilder: (context, index) {
        final entry = entries[index];

        return _EntryCard(
          entry: entry,

          onTap: entry.type == ListEntryType.list
              ? () => onOpenList(entry)
              : () => onToggleItem(entry),

          onToggle: entry.type == ListEntryType.item
              ? () => onToggleItem(entry)
              : null,

          onEdit: () => onEdit(entry),

          onDelete: () => onDelete(entry),
        );
      },
    );
  }
}

// ============================================================
// CARD
// ============================================================

class _EntryCard extends StatelessWidget {
  final ListEntry entry;

  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EntryCard({
    required this.entry,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final completed = entry.isCompleted;

    return Material(
      color: cardColor,

      borderRadius: BorderRadius.circular(20),

      child: InkWell(
        onTap: onTap,

        onLongPress: () {
          _showActions(context);
        },

        borderRadius: BorderRadius.circular(20),

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              Row(
                children: [
                  // ==================================================
                  // CHECKBOX / ICONA
                  // ==================================================
                  GestureDetector(
                    onTap: onToggle,

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),

                      width: 52,
                      height: 52,

                      decoration: BoxDecoration(
                        color: completed
                            ? primaryColor
                            : secondaryColor.withOpacity(0.35),

                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Icon(
                        completed ? Icons.check_rounded : entry.icon,

                        color: completed ? Colors.white : primaryColor,
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  // ==================================================
                  // TESTO
                  // ==================================================
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          entry.name,

                          maxLines: 1,

                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: completed ? mutedColor : darkTextColor,

                            fontSize: 17,

                            fontWeight: FontWeight.w700,

                            decoration: completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),

                        const SizedBox(height: 5),

                        if (entry.type == ListEntryType.list)
                          Text(
                            entry.children.isEmpty
                                ? 'Lista vuota'
                                : '${entry.completedCount} di ${entry.totalCount} completati',

                            style: const TextStyle(
                              color: secondaryTextColor,
                              fontSize: 13,
                            ),
                          )
                        else
                          Text(
                            completed ? 'Completato' : 'Elemento',

                            style: const TextStyle(
                              color: secondaryTextColor,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // FRECCIA LISTA
                  // ==================================================
                  if (entry.type == ListEntryType.list)
                    const Icon(Icons.chevron_right_rounded, color: mutedColor),
                ],
              ),

              // ==================================================
              // PROGRESS BAR
              // ==================================================
              if (entry.type == ListEntryType.list) ...[
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),

                        child: LinearProgressIndicator(
                          value: entry.progress,

                          minHeight: 6,

                          backgroundColor: dividerColor,

                          valueColor: const AlwaysStoppedAnimation<Color>(
                            primaryColor,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Text(
                      '${(entry.progress * 100).round()}%',

                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // MENU CARD
  // ==========================================================

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,

      backgroundColor: cardColor,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const _BottomSheetHandle(),

                const SizedBox(height: 20),

                Text(
                  entry.name,

                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 20),

                _CreateOption(
                  icon: Icons.edit_outlined,
                  title: 'Modifica',
                  subtitle: 'Cambia nome o icona',

                  onTap: () {
                    Navigator.pop(context);

                    onEdit();
                  },
                ),

                const SizedBox(height: 12),

                _CreateOption(
                  icon: Icons.delete_outline,
                  title: 'Elimina',
                  subtitle: 'Rimuovi definitivamente',

                  onTap: () {
                    Navigator.pop(context);

                    onDelete();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// SELETTORE ICONA
// ============================================================

class _IconSelector extends StatelessWidget {
  final IconData icon;

  final VoidCallback onTap;

  const _IconSelector({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(16),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: backgroundColor,

          borderRadius: BorderRadius.circular(16),
        ),

        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,

              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(0.35),

                borderRadius: BorderRadius.circular(13),
              ),

              child: Icon(icon, color: primaryColor),
            ),

            const SizedBox(width: 12),

            const Expanded(
              child: Text(
                'Scegli icona',

                style: TextStyle(
                  color: darkTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const Icon(Icons.chevron_right_rounded, color: mutedColor),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// EMPTY HOME
// ============================================================

class _EmptyHome extends StatelessWidget {
  const _EmptyHome();

  @override
  Widget build(BuildContext context) {
    return const _EmptyState(
      icon: Icons.format_list_bulleted_rounded,

      title: 'Ancora nessuna lista',

      subtitle: 'Inizia creando la tua prima lista.',
    );
  }
}

// ============================================================
// EMPTY LIST
// ============================================================

class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return const _EmptyState(
      icon: Icons.inventory_2_outlined,

      title: 'Lista vuota',

      subtitle: 'Premi + per aggiungere qualcosa.',
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyState extends StatelessWidget {
  final IconData icon;

  final String title;

  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Container(
            width: 105,
            height: 105,

            decoration: BoxDecoration(
              color: secondaryColor.withOpacity(0.35),

              shape: BoxShape.circle,
            ),

            child: Icon(icon, size: 48, color: primaryColor),
          ),

          const SizedBox(height: 28),

          Text(
            title,

            style: const TextStyle(
              color: darkTextColor,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            subtitle,

            textAlign: TextAlign.center,

            style: const TextStyle(color: secondaryTextColor, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// OPZIONE MENU
// ============================================================

class _CreateOption extends StatelessWidget {
  final IconData icon;

  final String title;

  final String subtitle;

  final VoidCallback onTap;

  const _CreateOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,

      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(18),

        child: Padding(
          padding: const EdgeInsets.all(17),

          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.35),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Icon(icon, color: primaryColor),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        color: darkTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,

                      style: const TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right_rounded, color: mutedColor),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HANDLE BOTTOM SHEET
// ============================================================

class _BottomSheetHandle extends StatelessWidget {
  const _BottomSheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,

      decoration: BoxDecoration(
        color: softColor,

        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
