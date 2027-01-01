import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/utils/custom_register_model.dart';
import '../../../core/utils/data_sheet_csv.dart';

const Color _excelGreen = Color(0xFF107C41);

/// First-time (and anytime editable) Excel Column & Staff Setup Wizard.
/// Lets Salons, Cafés, and Restaurants define their own columns like:
///   Services/Items: Hair Cut (₹300), Hair Wash (₹100), Hair Color (₹1200)
///   Staff/Servers:  Kanubhai, Jayeshbhai
Future<RegisterSheetConfig?> showRegisterSetupDialog({
  required final BuildContext context,
  required final RegisterSheetConfig initialConfig,
  required final bool isSalon,
  final String? category,
}) {
  return showDialog<RegisterSheetConfig>(
    context: context,
    barrierDismissible: initialConfig.setupCompleted,
    builder: (final ctx) => _RegisterSetupDialog(
      initialConfig: initialConfig,
      isSalon: isSalon,
      category: category,
    ),
  );
}

class _RegisterSetupDialog extends StatefulWidget {
  final RegisterSheetConfig initialConfig;
  final bool isSalon;
  final String? category;

  const _RegisterSetupDialog({
    required this.initialConfig,
    required this.isSalon,
    this.category,
  });

  @override
  State<_RegisterSetupDialog> createState() => _RegisterSetupDialogState();
}

class _RegisterSetupDialogState extends State<_RegisterSetupDialog> {
  late final List<TextEditingController> _itemNameCtrls;
  late final List<TextEditingController> _itemPriceCtrls;
  late final List<String> _itemIds;

  late final List<TextEditingController> _staffNameCtrls;
  late final List<String> _staffIds;
  final List<TextEditingController> _removedCtrls = [];

  @override
  void initState() {
    super.initState();
    _itemIds = widget.initialConfig.items.map((final c) => c.id).toList();
    _itemNameCtrls = widget.initialConfig.items
        .map((final c) => TextEditingController(text: c.name))
        .toList();
    _itemPriceCtrls = widget.initialConfig.items
        .map(
          (final c) => TextEditingController(
            text: DataSheetCsv.formatPaisePlain(c.pricePaise),
          ),
        )
        .toList();

    _staffIds = widget.initialConfig.staff.map((final s) => s.id).toList();
    _staffNameCtrls = widget.initialConfig.staff
        .map((final s) => TextEditingController(text: s.name))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _itemNameCtrls) {
      c.dispose();
    }
    for (final c in _itemPriceCtrls) {
      c.dispose();
    }
    for (final c in _staffNameCtrls) {
      c.dispose();
    }
    for (final c in _removedCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _itemIds.add('col_${DateTime.now().microsecondsSinceEpoch}');
      _itemNameCtrls.add(TextEditingController());
      _itemPriceCtrls.add(TextEditingController(text: '100'));
    });
  }

  void _removeItem(final int index) {
    if (_itemIds.length <= 1) {
      return;
    }
    setState(() {
      _itemIds.removeAt(index);
      _removedCtrls
        ..add(_itemNameCtrls.removeAt(index))
        ..add(_itemPriceCtrls.removeAt(index));
    });
  }

  void _addStaff() {
    setState(() {
      _staffIds.add('stf_${DateTime.now().microsecondsSinceEpoch}');
      _staffNameCtrls.add(
        TextEditingController(text: 'Staff ${_staffIds.length}'),
      );
    });
  }

  void _removeStaff(final int index) {
    setState(() {
      _staffIds.removeAt(index);
      _removedCtrls.add(_staffNameCtrls.removeAt(index));
    });
  }

  void _save() {
    final items = <RegisterColumn>[];
    for (var i = 0; i < _itemIds.length; i++) {
      final name = _itemNameCtrls[i].text.trim();
      if (name.isEmpty) {
        continue;
      }
      final pricePaise =
          DataSheetCsv.parseRupeesToPaise(_itemPriceCtrls[i].text) ?? 0;
      items.add(
        RegisterColumn(
          id: _itemIds[i],
          name: name,
          pricePaise: pricePaise < 0 ? 0 : pricePaise,
        ),
      );
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least 1 service or item column.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final staff = <RegisterStaff>[];
    for (var i = 0; i < _staffIds.length; i++) {
      final name = _staffNameCtrls[i].text.trim();
      if (name.isEmpty) {
        continue;
      }
      staff.add(RegisterStaff(id: _staffIds[i], name: name));
    }

    Navigator.pop(
      context,
      RegisterSheetConfig(
        items: items,
        staff: staff,
        setupCompleted: true,
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final cat = (widget.category ?? (widget.isSalon ? 'salon' : '')).toLowerCase();
    final isRest = cat == 'restaurant';
    final isCafe = cat == 'cafe';
    final itemLabel = widget.isSalon
        ? 'Services & Prices'
        : isRest
            ? 'Dishes & Prices'
            : isCafe
                ? 'Drinks, Bites & Prices'
                : 'Items & Prices';
    final staffLabel = widget.isSalon
        ? 'Stylists / Staff'
        : isRest
            ? 'Waiters / Staff'
            : isCafe
                ? 'Baristas / Staff'
                : 'Servers / Staff';
    final itemHint = widget.isSalon
        ? 'e.g. Hair Cut'
        : isRest
            ? 'e.g. Paneer Tikka'
            : 'e.g. Coffee';
    final staffFieldLabel = isRest ? 'Waiter / Staff' : 'Server / Staff';
    final firstStaffHint = widget.isSalon
        ? 'e.g. Kanubhai'
        : isRest
            ? 'e.g. Rameshbhai'
            : 'e.g. Barista 1';
    final secondStaffHint = widget.isSalon
        ? 'e.g. Jayeshbhai'
        : isRest
            ? 'e.g. Sureshbhai'
            : 'e.g. Barista 2';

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
            child: const Icon(Icons.view_column_rounded, color: _excelGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Setup Your Sheet Columns', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text(
                  'Edit anytime • Discount, Time, Payment & Total are auto-added',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(itemLabel, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  TextButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add_circle_outline, size: 17, color: _excelGreen),
                    label: const Text('Add Column', style: TextStyle(color: _excelGreen)),
                  ),
                ],
              ),
              ...List.generate(_itemIds.length, (final i) {
                return Padding(
                  key: ValueKey(_itemIds[i]),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _itemNameCtrls[i],
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: 'Column ${i + 1}',
                            hintText: itemHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _itemPriceCtrls[i],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            isDense: true,
                            labelText: 'Price (₹)',
                            prefixText: '₹',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: _itemIds.length > 1 ? AppColors.danger : Colors.grey,
                        ),
                        onPressed: _itemIds.length > 1 ? () => _removeItem(i) : null,
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(staffLabel, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  TextButton.icon(
                    onPressed: _addStaff,
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 17, color: _excelGreen),
                    label: const Text('Add Staff', style: TextStyle(color: _excelGreen)),
                  ),
                ],
              ),
              Text(
                isRest
                    ? 'Tap a waiter cell on a bill row to mark them as served (✓).'
                    : 'Each bill row shows 0 by default — tap 1 if that staff member did the work.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              ...List.generate(_staffIds.length, (final i) {
                return Padding(
                  key: ValueKey(_staffIds[i]),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: _excelGreen.withValues(alpha: 0.14),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _excelGreen),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _staffNameCtrls[i],
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: '$staffFieldLabel ${i + 1}',
                            hintText: i == 0 ? firstStaffHint : secondStaffHint,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove staff',
                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.danger),
                        onPressed: () => _removeStaff(i),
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
          label: const Text('Save Columns & Open Sheet'),
        ),
      ],
    );
  }
}
