import 'package:flutter/material.dart';

import '../shared/department_icons.dart';

const _teal = Color(0xFF115E59);
const _mint = Color(0xFFD9F5F1);
const _line = Color(0xFFD5E1E4);

/// Dialog to add a department: a name and an icon. Returns {name, icon} or null.
Future<Map<String, String>?> showDepartmentDialog(BuildContext context) {
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => const _DepartmentDialog(),
  );
}

class _DepartmentDialog extends StatefulWidget {
  const _DepartmentDialog();

  @override
  State<_DepartmentDialog> createState() => _DepartmentDialogState();
}

class _DepartmentDialogState extends State<_DepartmentDialog> {
  final _name = TextEditingController();
  String _icon = 'general';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتبي اسم القسم');
      return;
    }
    Navigator.pop(context, {'name': name, 'icon': _icon});
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('قسم جديد'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'اسم القسم'),
            ),
            const SizedBox(height: 16),
            const Text('اختاري أيقونة'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final entry in departmentIcons.entries)
                  _IconTile(
                    iconKey: entry.key,
                    label: entry.value.$2,
                    selected: _icon == entry.key,
                    onTap: () => setState(() => _icon = entry.key),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _save, child: const Text('حفظ')),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.iconKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _mint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? _teal : _line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            DeptIcon(iconKey, size: 26),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
