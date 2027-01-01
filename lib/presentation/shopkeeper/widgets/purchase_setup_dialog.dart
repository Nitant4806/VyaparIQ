import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/utils/restaurant_purchase_model.dart';

const Color _excelGreen = Color(0xFF107C41);
const List<String> _purchaseUnits = ['kg', 'L', 'pcs', 'pkt', 'cyl'];

/// First-time (and anytime editable) Restaurant Kitchen Purchase Column Setup.
/// Lets restaurant owners add, rename, or remove ingredient columns and choose
/// each column's unit (default: kg).
Future<PurchaseSheetConfig?> showPurchaseSetupDialog({
  required final BuildContext context,
  required final PurchaseSheetConfig initialConfig,
}) {
  return showDialog<PurchaseSheetConfig>(
    context: context,
    barrierDismissible: initialConfig.setupCompleted,
    builder: (final _) => _PurchaseSetupDialog(initialConfig: initialConfig),
  );
}

class _PurchaseSetupDialog extends StatefulWidget {
  final PurchaseSheetConfig initialConfig;

  const _PurchaseSetupDialog({required this.initialConfig});

  @override
  State<_PurchaseSetupDialog> createState() => _PurchaseSetupDialogState();
}

class _PurchaseSetupDialogState extends State<_PurchaseSetupDialog> {
  late final List<String> _ids;
  late final List<TextEditingController> _nameCtrls;
  late final List<String> _units;
  final List<TextEditingController> _removedCtrls = [];

  @override
  void initState() {
    super.initState();
    _ids = widget.initialConfig.columns.map((final c) => c.id).toList();
    _nameCtrls = widget.initialConfig.columns
        .map((final c) => TextEditingController(text: c.name))
        .toList();
    _units = widget.initialConfig.columns.map((final c) => c.unit).toList();
  }

  @override
  void dispose() {
    for (final c in _nameCtrls) {
      c.dispose();
    }
    for (final c in _removedCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _addColumn() {
    setState(() {
      _ids.add('ing_${DateTime.now().microsecondsSinceEpoch}');
      _nameCtrls.add(TextEditingController());
      _units.add('kg');
    });
  }

  void _removeColumn(final int index) {
    if (_ids.length <= 1) {
      return;
    }
    setState(() {
      _ids.removeAt(index);
      _removedCtrls.add(_nameCtrls.removeAt(index));
      _units.removeAt(index);
    });
  }

  void _save() {
    final cols = <PurchaseColumn>[];
    for (var i = 0; i < _ids.length; i++) {
      final name = _nameCtrls[i].text.trim();
      if (name.isEmpty) {
        continue;
      }
      cols.add(PurchaseColumn(id: _ids[i], name: name, unit: _units[i]));
    }
    if (cols.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least 1 ingredient column.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    Navigator.pop(
      context,
      PurchaseSheetConfig(columns: cols, setupCompleted: true),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _excelGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.kitchen_rounded, color: _excelGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kitchen Purchase Columns',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(
                  '1 row = 1 day • Track kg & ₹ paid for every raw material',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ingredients / Items',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                  TextButton.icon(
                    onPressed: _addColumn,
                    icon: const Icon(Icons.add_circle_outline, size: 17, color: _excelGreen),
                    label: const Text('Add Column', style: TextStyle(color: _excelGreen)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ...List.generate(_ids.length, (final i) {
                final curUnit = _purchaseUnits.contains(_units[i]) ? _units[i] : 'kg';
                return Padding(
                  key: ValueKey(_ids[i]),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _nameCtrls[i],
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: 'Item ${i + 1}',
                            hintText: 'e.g. Paneer, Chicken, Tomato',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 78,
                        child: DropdownButtonFormField<String>(
                          initialValue: curUnit,
                          isDense: true,
                          decoration: const InputDecoration(
                            isDense: true,
                            labelText: 'Unit',
                          ),
                          items: _purchaseUnits
                              .map((final u) => DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (final v) {
                            if (v != null) {
                              setState(() => _units[i] = v);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove column',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: _ids.length > 1 ? AppColors.danger : Colors.grey,
                        ),
                        onPressed: _ids.length > 1 ? () => _removeColumn(i) : null,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.initialConfig.setupCompleted)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: _excelGreen),
          onPressed: _save,
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Save Columns'),
        ),
      ],
    );
  }
}
