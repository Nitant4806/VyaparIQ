import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../data/models/business_model.dart';

/// 2-step admin business search:
/// 1. Touch search bar -> displays existing business types with counts.
/// 2. Select a business type -> search shop name within that type.
class AdminBusinessSearchBar extends StatefulWidget {
  final List<BusinessModel> businesses;
  final String selectedType;
  final String searchQuery;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<BusinessModel>? onBusinessSelected;
  final bool showResultsDropdown;

  const AdminBusinessSearchBar({
    super.key,
    required this.businesses,
    required this.selectedType,
    required this.searchQuery,
    required this.onTypeChanged,
    required this.onSearchChanged,
    this.onBusinessSelected,
    this.showResultsDropdown = false,
  });

  @override
  State<AdminBusinessSearchBar> createState() => _AdminBusinessSearchBarState();
}

class _AdminBusinessSearchBarState extends State<AdminBusinessSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _panelOpen = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.searchQuery;
    _focusNode.addListener(() {
      if (_focusNode.hasFocus && mounted) {
        setState(() => _panelOpen = true);
      }
    });
  }

  @override
  void didUpdateWidget(covariant final AdminBusinessSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text) {
      _controller.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final counts = <String, int>{};
    for (final b in widget.businesses) {
      final cat = b.category.trim().toLowerCase();
      if (cat.isEmpty) continue;
      counts[cat] = (counts[cat] ?? 0) + 1;
    }
    final types = counts.keys.toList()..sort();

    final matchingBusinesses = widget.businesses.where((final b) {
      final typeMatch = widget.selectedType == 'all' ||
          b.category.trim().toLowerCase() == widget.selectedType.toLowerCase();
      if (!typeMatch) return false;
      if (widget.searchQuery.trim().isEmpty) return true;
      final q = widget.searchQuery.trim().toLowerCase();
      return b.businessName.toLowerCase().contains(q) ||
          (b.ownerName?.toLowerCase().contains(q) ?? false) ||
          b.displayAddress.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          onTap: () => setState(() => _panelOpen = true),
          onChanged: widget.onSearchChanged,
          decoration: InputDecoration(
            hintText: widget.selectedType == 'all'
                ? 'Touch to pick business type, then search shop name...'
                : 'Search ${widget.selectedType.toUpperCase()} shop name...',
            prefixIcon: const Icon(Icons.search),
            prefix: widget.selectedType != 'all'
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InputChip(
                      label: Text(
                        widget.selectedType[0].toUpperCase() + widget.selectedType.substring(1),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      selected: true,
                      selectedColor: AppColors.primaryTeal.withValues(alpha: 0.16),
                      onDeleted: () {
                        widget.onTypeChanged('all');
                        setState(() => _panelOpen = true);
                      },
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                : null,
            suffixIcon: (_panelOpen || widget.searchQuery.isNotEmpty || widget.selectedType != 'all')
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      widget.onSearchChanged('');
                      widget.onTypeChanged('all');
                      _focusNode.unfocus();
                      setState(() => _panelOpen = false);
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        if (_panelOpen) ...[
          const SizedBox(height: 8),
          Material(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Step 1: Select Existing Business Type',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryTeal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (types.isEmpty)
                  Text(
                    'No businesses registered yet.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text('All (${widget.businesses.length})'),
                        selected: widget.selectedType == 'all',
                        onSelected: (final _) {
                          widget.onTypeChanged('all');
                          _focusNode.requestFocus();
                        },
                      ),
                      ...types.map((final type) {
                        final label = type[0].toUpperCase() + type.substring(1);
                        return ChoiceChip(
                          label: Text('$label (${counts[type]})'),
                          selected: widget.selectedType == type,
                          onSelected: (final _) {
                            widget.onTypeChanged(type);
                            _focusNode.requestFocus();
                          },
                        );
                      }),
                    ],
                  ),
                if (widget.showResultsDropdown &&
                    widget.onBusinessSelected != null &&
                    (widget.selectedType != 'all' || widget.searchQuery.trim().isNotEmpty)) ...[
                  const Divider(height: 20),
                  Text(
                    'Step 2: Matching Shops (${matchingBusinesses.length})',
                    style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  if (matchingBusinesses.isEmpty)
                    Text(
                      'No matching shop found.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    )
                  else
                    ...matchingBusinesses.take(6).map(
                          (final b) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.storefront_outlined, size: 20),
                            title: Text(b.businessName, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${b.category.toUpperCase()} • ${b.displayAddress}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              setState(() => _panelOpen = false);
                              _focusNode.unfocus();
                              widget.onBusinessSelected!(b);
                            },
                          ),
                        ),
                ],
              ],
            ),
            ),
          ),
        ],
      ],
    );
  }
}
