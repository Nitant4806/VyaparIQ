import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/transaction_model.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';

class DataEditorScreen extends ConsumerStatefulWidget {
  final String businessId;

  const DataEditorScreen({super.key, required this.businessId});

  @override
  ConsumerState<DataEditorScreen> createState() => _DataEditorScreenState();
}

class _DataEditorScreenState extends ConsumerState<DataEditorScreen> {
  DateTimeRange? _selectedDateRange;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 0;
  static const int _pageSize = 50;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDateRange = DateTimeRange(
      start: DateTime(now.year, now.month),
      end: now,
    );
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions({final bool loadMore = false}) async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final startDate = _selectedDateRange?.start;
      final endDate = _selectedDateRange?.end;
      
      final result = await ref.read(transactionRepositoryProvider).getTransactions(
        businessId: widget.businessId,
        startDate: startDate,
        endDate: endDate,
        limit: _pageSize,
        offset: loadMore ? _currentPage * _pageSize : 0,
      );

      result.fold(
        (final failure) {
          setState(() {
            _errorMessage = failure.message;
            _isLoading = false;
          });
        },
        (final transactions) {
          setState(() {
            if (loadMore) {
              _transactions.addAll(transactions);
            } else {
              _transactions = transactions;
            }
            _hasMore = transactions.length >= _pageSize;
            _currentPage = loadMore ? _currentPage + 1 : 1;
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Editor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddTransactionDialog,
            tooltip: 'Add Transaction',
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportData,
            tooltip: 'Export Data',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          _buildFilterBar(),
          
          // Search Bar
          _buildSearchBar(),

          if (_errorMessage != null)
            ErrorBanner(
              message: _errorMessage!,
              onRetry: _loadTransactions,
              onDismiss: () => setState(() => _errorMessage = null),
            ),

          // Transactions List
          Expanded(
            child: _buildTransactionsList(),
          ),
          
          // Load More
          if (_hasMore && !_isLoading)
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: OutlinedButton(
                onPressed: () => _loadTransactions(loadMore: true),
                child: const Text('Load More'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pickDateRange,
              icon: const Icon(Icons.date_range),
              label: Text(
                _selectedDateRange != null
                    ? '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}'
                    : 'Select Date Range',
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          if (_selectedDateRange != null)
            TextButton.icon(
              onPressed: () {
                setState(() => _selectedDateRange = null);
                _loadTransactions();
              },
              icon: const Icon(Icons.clear),
              label: const Text('Clear'),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search transactions...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                    _loadTransactions();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
        ),
        onChanged: (final value) {
          _searchQuery = value;
          // Debounce search
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_searchQuery == value) {
              _loadTransactions();
            }
          });
        },
      ),
    );
  }

  List<TransactionModel> get _filteredTransactions {
    if (_searchQuery.trim().isEmpty) return _transactions;
    final q = _searchQuery.trim().toLowerCase();
    return _transactions.where((final t) {
      final refMatch = t.transactionReference.toLowerCase().contains(q);
      final payMatch = (t.paymentMethod ?? '').toLowerCase().contains(q);
      final itemMatch = t.items?.any((final i) => i.productName.toLowerCase().contains(q)) ?? false;
      return refMatch || payMatch || itemMatch;
    }).toList();
  }

  Widget _buildTransactionsList() {
    final visibleTransactions = _filteredTransactions;
    if (visibleTransactions.isEmpty && !_isLoading) {
      return EmptyState(
        title: 'No Transactions Found',
        message: _selectedDateRange != null
            ? 'No transactions in the selected date range'
            : 'No transactions recorded yet',
        action: FilledButton.icon(
          onPressed: _showAddTransactionDialog,
          icon: const Icon(Icons.add),
          label: const Text('Add Transaction'),
        ),
      );
    }

    if (_isLoading && _transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        itemCount: visibleTransactions.length + (_isLoading ? 1 : 0),
        separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
        itemBuilder: (final context, final index) {
          if (index >= visibleTransactions.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          final transaction = visibleTransactions[index];
          return _TransactionTile(
            transaction: transaction,
            onEdit: () => _showEditTransactionDialog(transaction),
            onDelete: () => _confirmDeleteTransaction(transaction),
          );
        },
      ),
    );
  }

  Widget _TransactionTile({
    required final TransactionModel transaction,
    required final VoidCallback onEdit,
    required final VoidCallback onDelete,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
          child: Icon(Icons.receipt, color: theme.colorScheme.primary),
        ),
        title: Text(
          transaction.transactionReference,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  CurrencyFormatter.formatPaise(transaction.netAmountPaise),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _formatDate(transaction.transactionDate),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (transaction.items != null && transaction.items!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${transaction.items!.length} items • ${transaction.totalQuantity} units',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (final value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (final context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')]),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))]),
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    if (picked != null) {
      setState(() => _selectedDateRange = picked);
      _loadTransactions();
    }
  }

  void _showAddTransactionDialog() {
    _showTransactionDialog();
  }

  void _showEditTransactionDialog(final TransactionModel transaction) {
    _showTransactionDialog(transaction: transaction);
  }

  void _showTransactionDialog({final TransactionModel? transaction}) {
    final isEditing = transaction != null;
    final formKey = GlobalKey<FormState>();
    DateTime selectedDate = transaction?.transactionDate ?? DateTime.now();
    final refController = TextEditingController(text: isEditing ? transaction.transactionReference : '');
    final dateController = TextEditingController(text: _formatDate(selectedDate));
    final grossController = TextEditingController(text: isEditing ? (transaction.grossAmountPaise / 100).toStringAsFixed(2) : '');
    final discountController = TextEditingController(text: isEditing ? (transaction.discountPaise / 100).toStringAsFixed(2) : '0');
    final refundController = TextEditingController(text: isEditing ? (transaction.refundPaise / 100).toStringAsFixed(2) : '0');
    final paymentController = TextEditingController(text: isEditing ? (transaction.paymentMethod ?? '') : '');
    final reasonController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: refController,
                  decoration: const InputDecoration(labelText: 'Reference *'),
                  validator: (final v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: dateController,
                  decoration: const InputDecoration(labelText: 'Date *'),
                  readOnly: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      selectedDate = picked;
                      dateController.text = _formatDate(picked);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: grossController,
                  decoration: const InputDecoration(labelText: 'Gross Amount (₹) *'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (final v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed < 0) return 'Enter a valid non-negative amount';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: discountController,
                  decoration: const InputDecoration(labelText: 'Discount (₹)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (final v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed < 0) return 'Enter a valid non-negative amount';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: refundController,
                  decoration: const InputDecoration(labelText: 'Refund (₹)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (final v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed < 0) return 'Enter a valid non-negative amount';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: paymentController,
                  decoration: const InputDecoration(labelText: 'Payment Method'),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: reasonController,
                    decoration: const InputDecoration(labelText: 'Reason for Modification *'),
                    validator: (final v) => v == null || v.trim().isEmpty ? 'Audit reason is required' : null,
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final grossPaise = ((double.tryParse(grossController.text.trim()) ?? 0) * 100).round();
              final discountPaise = ((double.tryParse(discountController.text.trim()) ?? 0) * 100).round();
              final refundPaise = ((double.tryParse(refundController.text.trim()) ?? 0) * 100).round();
              final paymentMethod = paymentController.text.trim().isEmpty ? null : paymentController.text.trim();
              final txRepo = ref.read(transactionRepositoryProvider);
              final actorId = Supabase.instance.client.auth.currentUser?.id;

              if (isEditing) {
                final updates = <String, dynamic>{
                  'transaction_reference': refController.text.trim(),
                  'transaction_date': selectedDate.toIso8601String().split('T').first,
                  'gross_amount_paise': grossPaise,
                  'discount_paise': discountPaise,
                  'refund_paise': refundPaise,
                  'payment_method': paymentMethod,
                };
                final result = await txRepo.updateTransaction(transaction.id, updates);
                await result.fold(
                  (final failure) async {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Update failed: ${failure.message}'), backgroundColor: AppColors.danger),
                      );
                    }
                  },
                  (final updated) async {
                    if (actorId != null) {
                      await _writeAuditLog(
                        actorId: actorId,
                        action: 'update',
                        entityId: transaction.id,
                        oldValues: {
                          'transaction_reference': transaction.transactionReference,
                          'transaction_date': transaction.transactionDate.toIso8601String().split('T').first,
                          'gross_amount_paise': transaction.grossAmountPaise,
                          'discount_paise': transaction.discountPaise,
                          'refund_paise': transaction.refundPaise,
                          'payment_method': transaction.paymentMethod,
                        },
                        newValues: updates,
                        reason: reasonController.text.trim(),
                      );
                    }
                    await txRepo.recalculateDailySummary(widget.businessId, selectedDate);
                    if (transaction.transactionDate != selectedDate) {
                      await txRepo.recalculateDailySummary(widget.businessId, transaction.transactionDate);
                    }
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaction updated and analytics recalculated')),
                      );
                    }
                    await _loadTransactions();
                  },
                );
              } else {
                final now = DateTime.now();
                final newTx = TransactionModel(
                  id: '',
                  businessId: widget.businessId,
                  transactionReference: refController.text.trim(),
                  transactionDate: selectedDate,
                  grossAmountPaise: grossPaise,
                  discountPaise: discountPaise,
                  refundPaise: refundPaise,
                  paymentMethod: paymentMethod,
                  createdAt: now,
                  updatedAt: now,
                );
                final result = await txRepo.createTransaction(newTx);
                await result.fold(
                  (final failure) async {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Create failed: ${failure.message}'), backgroundColor: AppColors.danger),
                      );
                    }
                  },
                  (final created) async {
                    if (actorId != null) {
                      await _writeAuditLog(
                        actorId: actorId,
                        action: 'create',
                        entityId: created.id,
                        newValues: {
                          'transaction_reference': created.transactionReference,
                          'transaction_date': created.transactionDate.toIso8601String().split('T').first,
                          'gross_amount_paise': created.grossAmountPaise,
                        },
                        reason: 'Manual admin entry',
                      );
                    }
                    await txRepo.recalculateDailySummary(widget.businessId, selectedDate);
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaction added and analytics recalculated')),
                      );
                    }
                    await _loadTransactions();
                  },
                );
              }
            },
            child: Text(isEditing ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteTransaction(final TransactionModel transaction) {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Are you sure you want to delete transaction "${transaction.transactionReference}"? This action will be recorded in audit logs.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: reasonController,
                decoration: const InputDecoration(labelText: 'Reason for Deletion *'),
                validator: (final v) => v == null || v.trim().isEmpty ? 'Audit reason is required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final txRepo = ref.read(transactionRepositoryProvider);
              final actorId = Supabase.instance.client.auth.currentUser?.id;
              final result = await txRepo.deleteTransaction(transaction.id);
              await result.fold(
                (final failure) async {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Delete failed: ${failure.message}'), backgroundColor: AppColors.danger),
                    );
                  }
                },
                (final _) async {
                  if (actorId != null) {
                    await _writeAuditLog(
                      actorId: actorId,
                      action: 'delete',
                      entityId: transaction.id,
                      oldValues: {
                        'transaction_reference': transaction.transactionReference,
                        'transaction_date': transaction.transactionDate.toIso8601String().split('T').first,
                        'gross_amount_paise': transaction.grossAmountPaise,
                        'discount_paise': transaction.discountPaise,
                        'refund_paise': transaction.refundPaise,
                      },
                      reason: reasonController.text.trim(),
                    );
                  }
                  await txRepo.recalculateDailySummary(widget.businessId, transaction.transactionDate);
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Transaction deleted and analytics recalculated')),
                    );
                  }
                  await _loadTransactions();
                },
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _writeAuditLog({
    required final String actorId,
    required final String action,
    required final String entityId,
    final Map<String, dynamic>? oldValues,
    final Map<String, dynamic>? newValues,
    required final String reason,
  }) async {
    await Supabase.instance.client.from('audit_logs').insert({
      'actor_id': actorId,
      'business_id': widget.businessId,
      'action': action,
      'entity_type': 'transaction',
      'entity_id': entityId,
      'old_values': oldValues,
      'new_values': newValues,
      'reason': reason,
    });
  }

  Future<void> _exportData() async {
    if (_transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transactions to export')),
      );
      return;
    }

    try {
      final buffer = StringBuffer();
      buffer.writeln('transaction_reference,transaction_date,gross_amount_inr,discount_inr,refund_inr,net_amount_inr,payment_method');
      for (final tx in _filteredTransactions) {
        buffer.writeln(
          '"${tx.transactionReference}",${tx.transactionDate.toIso8601String().split('T').first},'
          '${(tx.grossAmountPaise / 100).toStringAsFixed(2)},'
          '${(tx.discountPaise / 100).toStringAsFixed(2)},'
          '${(tx.refundPaise / 100).toStringAsFixed(2)},'
          '${(tx.netAmountPaise / 100).toStringAsFixed(2)},'
          '"${tx.paymentMethod ?? ''}"',
        );
      }

      final csvString = buffer.toString();

      if (kIsWeb) {
        await Clipboard.setData(ClipboardData(text: csvString));
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (final dialogCtx) => AlertDialog(
              title: Text('Export Ready (${_filteredTransactions.length} rows)'),
              content: SizedBox(
                width: 520,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CSV has been copied to your clipboard.'),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          csvString,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        }
        return;
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/vyapariq_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csvString);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${_filteredTransactions.length} rows to ${file.path}')),
        );
      }
      await OpenFilex.open(file.path);
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  String _formatDate(final DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}