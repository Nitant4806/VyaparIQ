
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../data/models/import_model.dart';
import '../../../../data/services/audit_log_service.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/providers/app_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';

class DataUploadScreen extends ConsumerStatefulWidget {
  final String businessId;

  const DataUploadScreen({super.key, required this.businessId});

  @override
  ConsumerState<DataUploadScreen> createState() => _DataUploadScreenState();
}

class _DataUploadScreenState extends ConsumerState<DataUploadScreen> {
  int _currentStep = 0;
  PlatformFile? _selectedFile;
  String? _selectedImportType;
  Map<String, String> _columnMapping = {};
  ImportPreviewModel? _preview;
  DataImportModel? _importRecord;
  bool _isProcessing = false;
  bool _dismissedValidationBanner = false;
  String? _errorMessage;
  String _businessCategory = 'other';
  String? _businessName;
  final TextEditingController _customTypeController = TextEditingController();
  final TextEditingController _customFieldsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) => _resolveBusinessMeta());
  }

  @override
  void dispose() {
    _customTypeController.dispose();
    _customFieldsController.dispose();
    super.dispose();
  }

  Future<void> _resolveBusinessMeta() async {
    try {
      final businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
      final match = businesses.where((final b) => b.id == widget.businessId).firstOrNull;
      if (match != null) {
        if (mounted) {
          setState(() {
            _businessCategory = match.category.toLowerCase();
            _businessName = match.businessName;
          });
        }
        return;
      }
      final row = await Supabase.instance.client
          .from('businesses')
          .select('business_name, category')
          .eq('id', widget.businessId)
          .maybeSingle();
      if (row != null && mounted) {
        setState(() {
          _businessCategory = (row['category']?.toString() ?? 'other').toLowerCase();
          _businessName = row['business_name']?.toString();
        });
      }
    } catch (_) {
      // Safe fallback when running offline/in widget tests
    }
  }

  final List<String> _importTypes = [
    'sales_transactions',
    'daily_summary',
    'products',
    'services',
    'expenses',
    'custom',
  ];

  final Map<String, List<String>> _requiredColumns = {
    'sales_transactions': ['transaction_reference', 'transaction_date', 'gross_amount_paise'],
    'products': ['product_name'],
    'services': ['service_name'],
    'expenses': ['expense_category', 'expense_date', 'amount_paise'],
    'daily_summary': ['summary_date', 'total_sales_paise', 'total_orders', 'net_sales_paise'],
    'custom': [],
  };

  String get _effectiveImportType {
    if (_selectedImportType == 'custom') {
      final raw = _customTypeController.text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
      return raw.isNotEmpty ? raw : 'custom';
    }
    return _selectedImportType ?? 'sales_transactions';
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Data'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
      ),
      body: Column(
        children: [
          // Step Indicator
          _buildStepIndicator(),
          
          // Content
          Expanded(
            child: _buildStepContent(),
          ),
          
          // Navigation Buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = [
      'Select File',
      'Choose Type',
      'Map Columns',
      'Preview & Import',
    ];

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: steps.asMap().entries.map((final entry) {
          final index = entry.key;
          final label = entry.value;
          final isActive = index <= _currentStep;
          final isCompleted = index < _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          border: Border.all(
                            color: isActive
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outlineVariant,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isCompleted
                              ? const Icon(Icons.check, size: 16, color: Colors.white)
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isActive
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                          color: isActive
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                if (index < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 28),
                      color: index < _currentStep
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildFileSelectionStep();
      case 1:
        return _buildImportTypeStep();
      case 2:
        return _buildColumnMappingStep();
      case 3:
        return _buildPreviewImportStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFileSelectionStep() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Data File',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload a CSV or Excel file containing your business data. Maximum file size: 10MB.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          
          // Drop Zone
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.spacingXl),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _selectedFile != null
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                color: _selectedFile != null
                    ? theme.colorScheme.primaryContainer.withValues( alpha: 0.3)
                    : theme.colorScheme.surfaceContainerHighest.withValues( alpha: 0.5),
              ),
              child: Column(
                children: [
                  Icon(
                    _selectedFile != null ? Icons.check_circle : Icons.cloud_upload_outlined,
                    size: 48,
                    color: _selectedFile != null
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    _selectedFile != null
                        ? 'File Selected: ${_selectedFile!.name}'
                        : 'Drag & drop or click to select file',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _selectedFile != null
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_selectedFile != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${(_selectedFile!.size / 1024).toStringAsFixed(1)} KB • ${_selectedFile!.extension?.toUpperCase()}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          if (_selectedFile != null) ...[
            const SizedBox(height: AppDimensions.spacingLg),
            _buildFileInfoCard(),
          ],

          const SizedBox(height: AppDimensions.spacingMd),
          OutlinedButton.icon(
            onPressed: _showQuickDailyEntryDialog,
            icon: const Icon(Icons.edit_calendar),
            label: const Text('Or Enter Daily Data Manually'),
          ),
          
          if (_errorMessage != null)
            ErrorBanner(
              message: _errorMessage!,
              onDismiss: () => setState(() => _errorMessage = null),
            ),
        ],
      ),
    );
  }

  Widget _buildFileInfoCard() {
    final theme = Theme.of(context);
    final file = _selectedFile!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('File Details', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppDimensions.spacingSm),
            _InfoRow(label: 'Name', value: file.name),
            _InfoRow(label: 'Size', value: '${(file.size / 1024).toStringAsFixed(1)} KB'),
            _InfoRow(label: 'Type', value: file.extension?.toUpperCase() ?? 'Unknown'),
            _InfoRow(label: 'Path', value: kIsWeb ? 'Browser memory' : (file.path ?? 'From memory')),
          ],
        ),
      ),
    );
  }

  Widget _buildImportTypeStep() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Data Type',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose the type of data you are uploading. This determines how the data will be processed and validated.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _importTypes.length,
            separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingSm),
            itemBuilder: (final context, final index) {
              final type = _importTypes[index];
              final isSelected = _selectedImportType == type;
              final requiredCols = _requiredColumns[type] ?? [];
              
              return InkWell(
                onTap: () => setState(() => _selectedImportType = type),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingMd),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    color: isSelected ? theme.colorScheme.primaryContainer.withValues( alpha: 0.3) : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                            width: 2,
                          ),
                          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatImportType(type),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected ? theme.colorScheme.primary : null,
                              ),
                            ),
                            if (requiredCols.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: requiredCols.map((final col) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                  ),
                                  child: Text(
                                    col,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                )).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_selectedImportType == 'custom') ...[
            const SizedBox(height: AppDimensions.spacingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customize Import Type',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _customTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Custom Type Name (e.g. Appointments, Packages)',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _customFieldsController,
                    decoration: const InputDecoration(
                      labelText: 'Target Columns (comma-separated, optional)',
                      hintText: 'e.g. client_name, service_name, price_paise, date',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildColumnMappingStep() {
    final theme = Theme.of(context);

    if (_preview == null) {
      return _buildLoadingPreview();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Map Columns',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Match your file columns to the required fields. We\'ve suggested mappings based on column names.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          
          if (!_dismissedValidationBanner && _preview!.errors.isNotEmpty) ...[
            ErrorBanner(
              message: 'Found ${_preview!.errors.length} validation errors in the data.',
              onDismiss: () => setState(() => _dismissedValidationBanner = true),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
          ],
          
          _buildColumnMappingTable(),
          
          const SizedBox(height: AppDimensions.spacingLg),
          
          // Auto-map button
          OutlinedButton.icon(
            onPressed: _autoMapColumns,
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Auto-Map Columns'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingPreview() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: AppColors.danger, size: 48),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.danger),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              FilledButton.icon(
                onPressed: () {
                  setState(() => _errorMessage = null);
                  _loadPreview();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            'Analyzing file...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumnMappingTable() {
    final theme = Theme.of(context);
    final sourceHeaders = _preview?.headers ?? [];
    final targetFields = _getTargetFields();
    final suggestedMapping = _preview?.suggestedMapping ?? {};

    return Card(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusMd)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text('File Column', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600))),
                Expanded(flex: 2, child: Text('Map To', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600))),
                Expanded(child: Text('Type', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600))),
                const SizedBox(width: 40),
              ],
            ),
          ),
          
          // Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sourceHeaders.length,
            separatorBuilder: (final _, final __) => Divider(height: 1, color: theme.colorScheme.outlineVariant),
            itemBuilder: (final context, final index) {
              final header = sourceHeaders[index];
              final suggested = suggestedMapping[header];
              final isRequired = _isFieldRequired(suggested ?? '');
              
              return Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            header,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                          ),
                          if (_preview!.rows.isNotEmpty && _preview!.rows.first.containsKey(header))
                            Text(
                              'Sample: ${_preview!.rows.first[header] ?? "N/A"}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontFamily: 'monospace',
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: () {
                          final selected = _columnMapping[header] ?? suggested ?? '';
                          return targetFields.contains(selected) ? selected : '';
                        }(),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('-- Ignore --', overflow: TextOverflow.ellipsis),
                          ),
                          ...targetFields.map((final field) => DropdownMenuItem(
                            value: field,
                            child: Text(_formatFieldName(field), overflow: TextOverflow.ellipsis),
                          )),
                        ],
                        onChanged: (final value) {
                          setState(() {
                            if (value != null && value.isNotEmpty) {
                              _columnMapping[header] = value;
                            } else {
                              _columnMapping.remove(header);
                            }
                          });
                        },
                      ),
                    ),
Expanded(
                      child: Text(
                        _getFieldType(_columnMapping[header] ?? suggested ?? ''),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    isRequired
                        ? const Icon(Icons.star, size: 16, color: AppColors.warning)
                        : const SizedBox(width: 40),
                  ],
                ),
              );
            },
          ),
          if (_selectedImportType == 'custom') ...[
            const SizedBox(height: AppDimensions.spacingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customize Import Type',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _customTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Custom Type Name (e.g. Appointments, Packages)',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _customFieldsController,
                    decoration: const InputDecoration(
                      labelText: 'Target Columns (comma-separated, optional)',
                      hintText: 'e.g. client_name, service_name, price_paise, date',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewImportStep() {
    final theme = Theme.of(context);

    if (_preview == null) {
      return _buildLoadingPreview();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview & Import',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Review the data preview, fix any flagged rows, and confirm import.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.primaryTeal),
                label: Text(
                  '${_businessName ?? 'Business'} • ${_businessCategory.toUpperCase()} Validation Rules',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Total Rows',
                  value: _preview!.totalRows.toString(),
                  icon: Icons.table_rows,
                  color: AppColors.primaryTeal,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: _SummaryCard(
                  label: 'Valid Rows',
                  value: (_preview!.totalRows - _preview!.errors.length).toString(),
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: _SummaryCard(
                  label: 'Errors',
                  value: _preview!.errors.length.toString(),
                  icon: Icons.error,
                  color: _preview!.errors.isEmpty ? AppColors.success : AppColors.danger,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: _SummaryCard(
                  label: 'Warnings',
                  value: _preview!.warnings.length.toString(),
                  icon: Icons.warning,
                  color: _preview!.warnings.isEmpty ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppDimensions.spacingLg),
          
          // Data Preview Table
          if (_preview!.rows.isNotEmpty) ...[
            Text('Data Preview (First 20 rows)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppDimensions.spacingMd),
            _buildPreviewTable(),
          ],
          
          const SizedBox(height: AppDimensions.spacingLg),
          
          // Errors
          if (_preview!.errors.isNotEmpty) ...[
            Text(
              _parsedCsvRows.isNotEmpty
                  ? 'Validation Errors (Tap Fix to correct before importing)'
                  : 'Validation Errors',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ...(_preview!.errors.take(15).map(
                  (final error) => _ErrorItem(
                    error: error,
                    onFix: _parsedCsvRows.isNotEmpty && error.rowIndex >= 0 && error.rowIndex < _parsedCsvRows.length
                        ? () => _showFixRowDialog(error.rowIndex)
                        : null,
                  ),
                )),
            if (_preview!.errors.length > 15)
              Text('... and ${_preview!.errors.length - 15} more errors', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppDimensions.spacingLg),
          ],
          
          // Warnings
          if (_preview!.warnings.isNotEmpty) ...[
            Text('Warnings', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppDimensions.spacingMd),
            ...(_preview!.warnings.take(10).map(
                  (final warning) => _WarningItem(
                    warning: warning,
                    onFix: _parsedCsvRows.isNotEmpty &&
                            warning.rowIndex >= 0 &&
                            warning.rowIndex < _parsedCsvRows.length
                        ? () => _showFixRowDialog(warning.rowIndex)
                        : null,
                  ),
                )),
            const SizedBox(height: AppDimensions.spacingLg),
          ],

          if (_errorMessage != null) ...[
            ErrorBanner(
              message: _errorMessage!,
              onDismiss: () => setState(() => _errorMessage = null),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
          ],
          
          // Import Button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isProcessing ? null : _executeImport,
              icon: _isProcessing
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload),
              label: Text(_isProcessing ? 'Importing...' : 'Import Data'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewTable() {
    final theme = Theme.of(context);
    final headers = _preview!.headers;
    final rows = _preview!.rows.take(10).toList();

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 16,
          headingRowColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerHighest),
          columns: headers.map((final h) => DataColumn(
            label: Text(h, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
          )).toList(),
          rows: rows.map((final row) => DataRow(
            cells: headers.map((final h) => DataCell(
              Text(
                row[h]?.toString() ?? '',
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )).toList(),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            SizedBox(
              width: 100,
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                child: const Text('Back'),
              ),
            )
          else
            const SizedBox(width: 100),
          if (_currentStep < 3)
            SizedBox(
              width: 100,
              child: FilledButton(
                onPressed: _canProceed() ? _goToNextStep : null,
                child: Text(_currentStep == 2 ? 'Preview' : 'Next'),
              ),
            )
          else
            const SizedBox(width: 80),
        ],
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedFile != null;
      case 1:
        return _selectedImportType != null;
      case 2:
        return _preview != null && _columnMapping.isNotEmpty;
      default:
        return true;
    }
  }

  Future<void> _goToNextStep() async {
    if (_currentStep == 0) {
      // File selected, move to Data Type selection
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      // Data Type selected, parse/load preview & auto-map columns, then go to Mapping
      setState(() => _currentStep = 2);
      await _loadPreview();
    } else if (_currentStep == 2) {
      // Mapping done, re-validate CSV rows against user mapping before Preview & Import
      if (_parsedCsvRows.isNotEmpty && _preview != null) {
        final (errors, warnings) = _validateRowsWithMapping(
          _parsedCsvRows,
          _columnMapping,
          _selectedImportType ?? 'sales_transactions',
        );
        setState(() {
          _preview = _preview!.copyWith(errors: errors, warnings: warnings);
          _currentStep = 3;
        });
        return;
      }
      if (_parsedCsvRows.isEmpty && _importRecord != null) {
        await _generateFullPreview();
      }
      if (mounted) setState(() => _currentStep = 3);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.allowedFileExtensions,
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.size > AppConstants.maxFileSizeBytes) {
        setState(() => _errorMessage = 'File size exceeds 10MB limit');
        return;
      }
      setState(() {
        _selectedFile = file;
        _errorMessage = null;
      });
    }
  }

  List<Map<String, dynamic>> _parsedCsvRows = [];

  Future<void> _loadPreview() async {
    if (_selectedFile == null) return;

    setState(() {
      _dismissedValidationBanner = false;
      _errorMessage = null;
      _parsedCsvRows = [];
      _preview = null;
    });

    final ext = _selectedFile!.extension?.toLowerCase();
    if (ext == 'csv' && _selectedFile!.bytes != null) {
      try {
        final preview = _parseCsvLocally(_selectedFile!.bytes!);
        if (!mounted) return;
        setState(() {
          _preview = preview;
          _columnMapping = Map<String, String>.from(preview.suggestedMapping);
        });
        return;
      } on Exception catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Failed to parse CSV: $e';
        });
        return;
      }
    }

    try {
      // Upload file for non-CSV (XLSX/XLS) processing via Edge Function
      final uploadResult = await ref.read(dataUploadProvider.notifier).uploadFile(
        _selectedFile!,
        widget.businessId,
        _selectedImportType ?? 'sales_transactions',
      );

      String? uploadedPath;
      Failure? uploadFailure;
      uploadResult.fold(
        (final failure) => uploadFailure = failure,
        (final path) => uploadedPath = path,
      );
      if (uploadFailure != null || uploadedPath == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage = uploadFailure?.message ?? 'Upload failed';
        });
        return;
      }

      final recordResult = await ref.read(dataUploadProvider.notifier).createImportRecord(
        businessId: widget.businessId,
        fileName: _selectedFile!.name,
        filePath: uploadedPath!,
        importType: _effectiveImportType,
      );

      DataImportModel? createdRecord;
      Failure? recordFailure;
      recordResult.fold(
        (final failure) => recordFailure = failure,
        (final record) => createdRecord = record,
      );
      if (recordFailure != null || createdRecord == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage = recordFailure?.message ?? 'Could not create import record';
        });
        return;
      }

      _importRecord = createdRecord;
      await _generateFullPreview();
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  String? _matchHeaderAlias(final String rawHeader, final List<String> targetFields) {
    final norm = rawHeader
        .replaceFirst('\uFEFF', '')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (norm.isEmpty) return null;
    if (targetFields.contains(norm)) return norm;

    const exactAliases = <String, List<String>>{
      // sales_transactions
      'transaction_reference': [
        'bill_no', 'bill_number', 'bill_id', 'bill',
        'invoice_no', 'invoice_number', 'invoice_id', 'invoice',
        'order_id', 'order_no', 'order_number',
        'receipt_no', 'receipt_number', 'voucher_no',
        'txn_id', 'txn_no', 'transaction_id', 'tx_id',
        'ref', 'ref_no', 'reference', 'reference_no',
      ],
      'transaction_date': [
        'date', 'bill_date', 'invoice_date', 'order_date',
        'txn_date', 'sale_date', 'sales_date', 'billing_date',
        'created_at', 'created_date',
      ],
      'transaction_time': [
        'time', 'bill_time', 'invoice_time', 'order_time', 'txn_time', 'created_time',
      ],
      'gross_amount_paise': [
        'gross_amount', 'gross_sales', 'gross_total', 'gross',
        'amount', 'total', 'total_amount', 'bill_amount', 'invoice_amount',
        'order_amount', 'sales_amount', 'sale_amount', 'subtotal', 'sub_total',
        'net_amount', 'revenue', 'value',
      ],
      'discount_paise': ['discount', 'discounts', 'discount_amount', 'disc', 'disc_amt', 'total_discount'],
      'refund_paise': ['refund', 'refunds', 'refund_amount', 'return_amount', 'returns'],
      'payment_method': ['payment_mode', 'payment_type', 'pay_mode', 'payment', 'mode', 'method', 'tender'],

      // daily_summary
      'summary_date': ['date', 'day', 'summary_day', 'report_date', 'business_date', 'txn_date'],
      'total_sales_paise': ['total_sales', 'gross_sales', 'gross_revenue', 'total_revenue', 'revenue', 'sales', 'gross_amount', 'total_amount'],
      'total_orders': ['orders', 'order_count', 'bills', 'bill_count', 'transactions', 'txn_count', 'invoices'],
      'total_discounts_paise': ['total_discounts', 'discounts', 'discount', 'discount_amount'],
      'total_refunds_paise': ['total_refunds', 'refunds', 'refund', 'refund_amount'],
      'net_sales_paise': ['net_sales', 'net_revenue', 'net_amount', 'net_total'],
      'total_customers': ['customers', 'customer_count', 'unique_customers', 'guests', 'footfall'],
      'data_completeness': ['completeness', 'data_status'],

      // products
      'product_name': ['item', 'item_name', 'name', 'menu_item', 'service', 'service_name', 'product', 'dish', 'title'],
      'category': ['item_category', 'menu_category', 'service_category', 'product_category', 'group'],
      'selling_price_paise': ['selling_price', 'price', 'rate', 'mrp', 'unit_price', 'sale_price'],
      'unit_cost_paise': ['unit_cost', 'cost', 'cost_price', 'purchase_price', 'cogs'],

      // expenses
      'expense_category': ['category', 'expense_type', 'type', 'head', 'expense_head'],
      'expense_date': ['date', 'bill_date', 'spent_date', 'paid_date'],
      'amount_paise': ['amount', 'expense_amount', 'total', 'cost', 'value'],
      'description': ['notes', 'note', 'remark', 'remarks', 'particulars', 'details'],
    };

    for (final target in targetFields) {
      final list = exactAliases[target];
      if (list != null && list.contains(norm)) {
        return target;
      }
    }

    // Substring fallback ordered from most specific to least specific
    for (final target in targetFields) {
      final list = exactAliases[target];
      if (list == null) continue;
      for (final alias in list) {
        if (alias.length >= 4 && (norm.contains(alias) || alias.contains(norm))) {
          return target;
        }
      }
    }
    return null;
  }

  DateTime? _parseFlexibleDate(final String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;
    final match = RegExp(r'^(\d{1,2})[/\-](\d{1,2})[/\-](\d{2,4})$').firstMatch(trimmed);
    if (match != null) {
      final d = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2)!);
      var y = int.tryParse(match.group(3)!);
      if (d != null && m != null && y != null) {
        if (y < 100) y += 2000;
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31) {
          return DateTime(y, m, d);
        }
      }
    }
    return null;
  }

  int? _parseIntOrPaise(final String? raw, {final String? sourceHeaderName, final String? targetField}) {
    if (raw == null) return null;
    final cleaned = raw
        .replaceAll('₹', '')
        .replaceAll(RegExp(r'\b(?:rs\.?|inr)\b', caseSensitive: false), '')
        .replaceAll(',', '')
        .trim();
    if (cleaned.isEmpty) return null;
    final asDouble = double.tryParse(cleaned);
    if (asDouble == null) return null;
    final headerLower = (sourceHeaderName ?? '').toLowerCase();
    final isExplicitPaiseSource = headerLower.contains('paise') || sourceHeaderName == null;
    if (targetField != null && targetField.endsWith('_paise') && !isExplicitPaiseSource) {
      return (asDouble * 100).round();
    }
    return int.tryParse(cleaned) ?? (asDouble * 100).round();
  }

  (List<ValidationErrorModel>, List<ValidationWarningModel>) _validateRowsWithMapping(
    final List<Map<String, dynamic>> rows,
    final Map<String, String> mapping,
    final String importType,
  ) {
    final errors = <ValidationErrorModel>[];
    final warnings = <ValidationWarningModel>[];
    String? resolvedFromProvider;
    try {
      final businesses = ref.read(businessManagementProvider).valueOrNull ?? [];
      resolvedFromProvider = businesses
          .where((final b) => b.id == widget.businessId)
          .map((final b) => b.category.toLowerCase())
          .firstOrNull;
    } catch (_) {}
    final businessCategory = resolvedFromProvider ?? _businessCategory;
    final seenRefs = <String>{};
    final tomorrow = DateTime.now().add(const Duration(days: 1));

    String? sourceColFor(final String target) =>
        mapping.entries.where((final e) => e.value == target).map((final e) => e.key).firstOrNull;

    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      if (importType == 'sales_transactions') {
        final refCol = sourceColFor('transaction_reference');
        final dateCol = sourceColFor('transaction_date');
        final grossCol = sourceColFor('gross_amount_paise');
        final discCol = sourceColFor('discount_paise');
        final refundCol = sourceColFor('refund_paise');
        final payCol = sourceColFor('payment_method');

        final refVal = refCol != null ? (row[refCol]?.toString().trim() ?? '') : '';
        if (refCol == null || refVal.isEmpty) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'transaction_reference', message: 'Missing transaction reference'));
        } else if (!seenRefs.add(refVal)) {
          warnings.add(ValidationWarningModel(rowIndex: i, field: 'transaction_reference', message: 'Duplicate bill/reference "$refVal" (will be merged on import)', value: refVal));
        }

        final parsedDate = dateCol != null ? _parseFlexibleDate(row[dateCol]?.toString()) : null;
        if (parsedDate == null) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'transaction_date', message: 'Invalid or missing date', value: dateCol != null ? row[dateCol] : null));
        } else if (parsedDate.isAfter(tomorrow)) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'transaction_date', message: 'Future date is not allowed', value: row[dateCol]));
        }

        final grossVal = grossCol != null ? _parseIntOrPaise(row[grossCol]?.toString(), sourceHeaderName: grossCol, targetField: 'gross_amount_paise') : null;
        if (grossVal == null || grossVal < 0) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'gross_amount_paise', message: 'Invalid or negative gross amount', value: grossCol != null ? row[grossCol] : null));
        } else {
          if (grossVal == 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'gross_amount_paise', message: 'Zero-amount $businessCategory bill requires correction', value: row[grossCol]));
          }
          final discVal = discCol != null ? (_parseIntOrPaise(row[discCol]?.toString(), sourceHeaderName: discCol, targetField: 'discount_paise') ?? 0) : 0;
          final refundVal = refundCol != null ? (_parseIntOrPaise(row[refundCol]?.toString(), sourceHeaderName: refundCol, targetField: 'refund_paise') ?? 0) : 0;

          if (discVal < 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'discount_paise', message: 'Negative discount', value: row[discCol]));
          } else if (refundVal < 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'refund_paise', message: 'Negative refund', value: row[refundCol]));
          } else if (discVal + refundVal > grossVal) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'discount_paise', message: 'Discount + Refund exceeds gross amount', value: row[discCol]));
          }

          // Per-business-type accuracy rules
          if (businessCategory == 'restaurant' || businessCategory == 'cafe') {
            final maxSingleBillPaise = businessCategory == 'cafe' ? 2000000 : 5000000;
            final maxBillLabel = businessCategory == 'cafe' ? '₹20,000' : '₹50,000';
            if (grossVal > 0 && discVal > grossVal * 0.4) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'discount_paise', message: 'High $businessCategory discount (>40%)', value: row[discCol]));
            }
            if (grossVal > maxSingleBillPaise) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'gross_amount_paise', message: 'Unusually high $businessCategory bill (>$maxBillLabel)', value: row[grossCol]));
            }
            if (payCol != null && (row[payCol]?.toString().trim().isEmpty ?? true)) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'payment_method', message: 'Missing payment method for $businessCategory bill'));
            }
          } else if (businessCategory == 'salon' || businessCategory == 'spa') {
            if (grossVal > 0 && discVal > grossVal * 0.5) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'discount_paise', message: 'High $businessCategory discount (>50%)', value: row[discCol]));
            }
            if (grossVal > 10000000) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'gross_amount_paise', message: 'Unusually high $businessCategory bill (>₹1,00,000)', value: row[grossCol]));
            }
          } else if (businessCategory == 'gym') {
            if (grossVal > 10000000) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'gross_amount_paise', message: 'Unusually high gym transaction (>₹1,00,000)', value: row[grossCol]));
            }
            if (grossVal > 0 && discVal > grossVal * 0.6) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'discount_paise', message: 'High gym membership discount (>60%)', value: row[discCol]));
            }
          } else if (businessCategory == 'retail') {
            if (grossVal > 0 && discVal > grossVal * 0.5) {
              warnings.add(ValidationWarningModel(rowIndex: i, field: 'discount_paise', message: 'High retail discount (>50%)', value: row[discCol]));
            }
          }
        }
      } else if (importType == 'daily_summary') {
        final dateCol = sourceColFor('summary_date');
        final salesCol = sourceColFor('total_sales_paise');
        final ordersCol = sourceColFor('total_orders');
        final discCol = sourceColFor('total_discounts_paise');
        final refundCol = sourceColFor('total_refunds_paise');

        final sumDate = dateCol != null ? _parseFlexibleDate(row[dateCol]?.toString()) : null;
        if (sumDate == null) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'summary_date', message: 'Invalid summary date', value: dateCol != null ? row[dateCol] : null));
        } else if (sumDate.isAfter(tomorrow)) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'summary_date', message: 'Future summary date is not allowed', value: row[dateCol]));
        }

        final salesVal = salesCol != null ? _parseIntOrPaise(row[salesCol]?.toString(), sourceHeaderName: salesCol, targetField: 'total_sales_paise') : null;
        if (salesVal == null || salesVal < 0) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'total_sales_paise', message: 'Invalid sales amount', value: salesCol != null ? row[salesCol] : null));
        }
        final ordersVal = ordersCol != null ? int.tryParse(row[ordersCol]?.toString().trim() ?? '') : null;
        if (ordersCol != null) {
          if (ordersVal == null || ordersVal < 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'total_orders', message: 'Invalid order count', value: row[ordersCol]));
          } else if ((salesVal ?? 0) > 0 && ordersVal == 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'total_orders', message: 'Order count cannot be 0 when sales > ₹0', value: row[ordersCol]));
          }
        }
        if (salesVal != null && salesVal >= 0) {
          final discVal = discCol != null ? (_parseIntOrPaise(row[discCol]?.toString(), sourceHeaderName: discCol, targetField: 'total_discounts_paise') ?? 0) : 0;
          final refVal = refundCol != null ? (_parseIntOrPaise(row[refundCol]?.toString(), sourceHeaderName: refundCol, targetField: 'total_refunds_paise') ?? 0) : 0;
          if (discVal < 0 || refVal < 0 || (discVal + refVal) > salesVal) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'total_discounts_paise', message: 'Discounts + Refunds exceed total sales'));
          }
        }
      } else if (importType == 'products') {
        final nameCol = sourceColFor('product_name');
        final priceCol = sourceColFor('selling_price_paise');
        if (nameCol == null || (row[nameCol]?.toString().trim().isEmpty ?? true)) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'product_name', message: 'Missing product/service name'));
        }
        if (priceCol != null) {
          final p = _parseIntOrPaise(row[priceCol]?.toString(), sourceHeaderName: priceCol, targetField: 'selling_price_paise');
          if (p == null || p < 0) {
            errors.add(ValidationErrorModel(rowIndex: i, field: 'selling_price_paise', message: 'Invalid selling price', value: row[priceCol]));
          }
        }
      } else if (importType == 'expenses') {
        final catCol = sourceColFor('expense_category');
        final dateCol = sourceColFor('expense_date');
        final amtCol = sourceColFor('amount_paise');
        if (catCol == null || (row[catCol]?.toString().trim().isEmpty ?? true)) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'expense_category', message: 'Missing expense category'));
        }
        if (dateCol == null || _parseFlexibleDate(row[dateCol]?.toString()) == null) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'expense_date', message: 'Invalid expense date', value: dateCol != null ? row[dateCol] : null));
        }
        if (amtCol == null || (_parseIntOrPaise(row[amtCol]?.toString(), sourceHeaderName: amtCol, targetField: 'amount_paise') ?? -1) < 0) {
          errors.add(ValidationErrorModel(rowIndex: i, field: 'amount_paise', message: 'Invalid amount', value: amtCol != null ? row[amtCol] : null));
        }
      }
    }
    return (errors, warnings);
  }

  ImportPreviewModel _parseCsvLocally(final Uint8List bytes) {
    final content = utf8.decode(bytes, allowMalformed: true).replaceFirst('\uFEFF', '');
    final lines = const LineSplitter().convert(content).where((final l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) {
      throw const FormatException('CSV file is empty');
    }

    final headers = _splitCsvLine(lines.first)
        .map((final h) => h.replaceFirst('\uFEFF', '').trim())
        .toList();
    final targetFields = _getTargetFields();
    final suggestedMapping = <String, String>{};
    final usedTargets = <String>{};
    for (final h in headers) {
      final matched = _matchHeaderAlias(h, targetFields);
      if (matched != null && !usedTargets.contains(matched)) {
        suggestedMapping[h] = matched;
        usedTargets.add(matched);
      }
    }

    final allRows = <Map<String, dynamic>>[];

    for (var i = 1; i < lines.length; i++) {
      final cells = _splitCsvLine(lines[i]);
      final rowMap = <String, dynamic>{};
      for (var c = 0; c < headers.length; c++) {
        rowMap[headers[c]] = c < cells.length ? cells[c].trim() : '';
      }
      allRows.add(rowMap);
    }

    final (errors, warnings) = _validateRowsWithMapping(
      allRows,
      suggestedMapping,
      _selectedImportType ?? 'sales_transactions',
    );

    _parsedCsvRows = allRows;

    return ImportPreviewModel(
      headers: headers,
      rows: allRows.take(20).toList(),
      totalRows: allRows.length,
      suggestedMapping: suggestedMapping,
      errors: errors,
      warnings: warnings,
    );
  }

  List<String> _splitCsvLine(final String line) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString());
    return result;
  }

  Future<void> _generateFullPreview() async {
    if (_importRecord == null) return;

    try {
      final previewResult = await ref.read(dataUploadProvider.notifier).previewFile(
        _importRecord!.filePath,
      );

      previewResult.fold(
        (final failure) {
          if (!mounted) return;
          setState(() {
            _errorMessage = failure.message;
          });
        },
        (final data) {
          final preview = ImportPreviewModel.fromJson(data);
          if (!mounted) return;
          setState(() {
            _preview = preview;
            if (_columnMapping.isEmpty) {
              _columnMapping = Map<String, String>.from(preview.suggestedMapping);
            }
          });
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  void _autoMapColumns() {
    if (_preview == null) return;

    final targetFields = _getTargetFields();
    final mapping = <String, String>{};
    final usedTargets = <String>{};

    // First prefer suggestedMapping entries that are valid for the current import type
    for (final entry in _preview!.suggestedMapping.entries) {
      if (targetFields.contains(entry.value) && !usedTargets.contains(entry.value)) {
        mapping[entry.key] = entry.value;
        usedTargets.add(entry.value);
      }
    }

    // Then run local alias detection for any remaining unmapped headers
    for (final header in _preview!.headers) {
      if (mapping.containsKey(header)) continue;
      final matched = _matchHeaderAlias(header, targetFields);
      if (matched != null && !usedTargets.contains(matched)) {
        mapping[header] = matched;
        usedTargets.add(matched);
      }
    }

    setState(() => _columnMapping = mapping);
  }

  Future<void> _executeImport() async {
    if (_columnMapping.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      // If CSV was parsed locally, import directly into Supabase
      if (_parsedCsvRows.isNotEmpty) {
        final client = Supabase.instance.client;
        final user = client.auth.currentUser;
        if (user == null) throw Exception('Session expired');

        final importType = _selectedImportType ?? 'sales_transactions';
        var filePath = '${widget.businessId}/${importType}_${DateTime.now().millisecondsSinceEpoch}.csv';
        try {
          final uploadRes = await ref.read(dataUploadProvider.notifier).uploadFile(
            _selectedFile!,
            widget.businessId,
            importType,
          );
          uploadRes.fold((final _) {}, (final path) => filePath = path);
        } on Exception catch (_) {
          // Proceed even if storage bucket upload fails
        }

        final importInsert = await client.from('data_imports').insert({
          'business_id': widget.businessId,
          'uploaded_by': user.id,
          'file_name': _selectedFile!.name,
          'file_path': filePath,
          'import_type': importType,
          'row_count': _parsedCsvRows.length,
          'status': 'processing',
          'import_metadata': {'column_mapping': _columnMapping},
        }).select().single();

        final importId = importInsert['id'] as String;
        final mappedRecords = <Map<String, dynamic>>[];
        final datesToRecalculate = <DateTime>{};

        for (final raw in _parsedCsvRows) {
          final mapped = <String, dynamic>{};
          final targetToSource = <String, String>{};
          _columnMapping.forEach((final src, final dest) {
            if (raw.containsKey(src)) {
              mapped[dest] = raw[src];
              targetToSource[dest] = src;
            }
          });

          if (importType == 'sales_transactions') {
            final txDateStr = mapped['transaction_date']?.toString() ?? '';
            final txDate = _parseFlexibleDate(txDateStr);
            if (txDate == null) continue;
            final grossPaise = _parseIntOrPaise(
              mapped['gross_amount_paise']?.toString(),
              sourceHeaderName: targetToSource['gross_amount_paise'],
              targetField: 'gross_amount_paise',
            );
            if (grossPaise == null || grossPaise < 0) continue;
            final isoDate = txDate.toIso8601String().split('T').first;
            datesToRecalculate.add(DateTime(txDate.year, txDate.month, txDate.day));
            var txRef = mapped['transaction_reference']?.toString().trim() ?? '';
            if (txRef.isEmpty) {
              txRef = 'ROW-${mappedRecords.length + 1}-$isoDate';
            }
            mappedRecords.add({
              'business_id': widget.businessId,
              'transaction_reference': txRef,
              'transaction_date': isoDate,
              'transaction_time': (mapped['transaction_time']?.toString().isNotEmpty ?? false)
                  ? mapped['transaction_time'].toString().trim()
                  : null,
              'gross_amount_paise': grossPaise,
              'discount_paise': _parseIntOrPaise(
                    mapped['discount_paise']?.toString(),
                    sourceHeaderName: targetToSource['discount_paise'],
                    targetField: 'discount_paise',
                  ) ??
                  0,
              'refund_paise': _parseIntOrPaise(
                    mapped['refund_paise']?.toString(),
                    sourceHeaderName: targetToSource['refund_paise'],
                    targetField: 'refund_paise',
                  ) ??
                  0,
              'payment_method': (mapped['payment_method']?.toString().isNotEmpty ?? false)
                  ? mapped['payment_method'].toString().trim()
                  : null,
              'source_import_id': importId,
            });
          } else if (importType == 'daily_summary') {
            final sumDate = _parseFlexibleDate(mapped['summary_date']?.toString());
            if (sumDate == null) continue;
            final totalSales = _parseIntOrPaise(
                  mapped['total_sales_paise']?.toString(),
                  sourceHeaderName: targetToSource['total_sales_paise'],
                  targetField: 'total_sales_paise',
                ) ??
                0;
            final totalDiscounts = _parseIntOrPaise(
                  mapped['total_discounts_paise']?.toString(),
                  sourceHeaderName: targetToSource['total_discounts_paise'],
                  targetField: 'total_discounts_paise',
                ) ??
                0;
            final totalRefunds = _parseIntOrPaise(
                  mapped['total_refunds_paise']?.toString(),
                  sourceHeaderName: targetToSource['total_refunds_paise'],
                  targetField: 'total_refunds_paise',
                ) ??
                0;
            final netSales = _parseIntOrPaise(
                  mapped['net_sales_paise']?.toString(),
                  sourceHeaderName: targetToSource['net_sales_paise'],
                  targetField: 'net_sales_paise',
                ) ??
                (totalSales - totalDiscounts - totalRefunds);
            mappedRecords.add({
              'business_id': widget.businessId,
              'summary_date': sumDate.toIso8601String().split('T').first,
              'total_sales_paise': totalSales,
              'total_orders': int.tryParse(mapped['total_orders']?.toString() ?? '0') ?? 0,
              'total_discounts_paise': totalDiscounts,
              'total_refunds_paise': totalRefunds,
              'net_sales_paise': netSales,
              'total_customers': int.tryParse(mapped['total_customers']?.toString() ?? ''),
              'data_completeness': (mapped['data_completeness']?.toString().isNotEmpty ?? false)
                  ? mapped['data_completeness'].toString()
                  : 'complete',
              'calculated_at': DateTime.now().toIso8601String(),
            });
          } else if (importType == 'products') {
            final name = mapped['product_name']?.toString().trim() ?? '';
            if (name.isEmpty) continue;
            mappedRecords.add({
              'business_id': widget.businessId,
              'product_name': name,
              'category': (mapped['category']?.toString().isNotEmpty ?? false) ? mapped['category'].toString().trim() : null,
              'selling_price_paise': _parseIntOrPaise(
                mapped['selling_price_paise']?.toString(),
                sourceHeaderName: targetToSource['selling_price_paise'],
                targetField: 'selling_price_paise',
              ),
              'unit_cost_paise': _parseIntOrPaise(
                mapped['unit_cost_paise']?.toString(),
                sourceHeaderName: targetToSource['unit_cost_paise'],
                targetField: 'unit_cost_paise',
              ),
              'status': (mapped['status']?.toString().isNotEmpty ?? false) ? mapped['status'].toString().trim() : 'active',
            });
          } else if (importType == 'expenses') {
            final expDate = _parseFlexibleDate(mapped['expense_date']?.toString());
            if (expDate == null) continue;
            mappedRecords.add({
              'business_id': widget.businessId,
              'expense_category': mapped['expense_category']?.toString().trim() ?? 'General',
              'expense_date': expDate.toIso8601String().split('T').first,
              'amount_paise': _parseIntOrPaise(
                    mapped['amount_paise']?.toString(),
                    sourceHeaderName: targetToSource['amount_paise'],
                    targetField: 'amount_paise',
                  ) ??
                  0,
              'description': mapped['description']?.toString(),
              'source_import_id': importId,
            });
          }
        }

        if (mappedRecords.isNotEmpty) {
          if (importType == 'sales_transactions') {
            // Merge duplicate transaction_references within the same CSV so
            // PostgreSQL ON CONFLICT DO UPDATE never affects the same row twice.
            final dedupedByRef = <String, Map<String, dynamic>>{};
            for (final rec in mappedRecords) {
              final refKey = rec['transaction_reference'] as String;
              final existing = dedupedByRef[refKey];
              if (existing == null) {
                dedupedByRef[refKey] = Map<String, dynamic>.from(rec);
              } else {
                existing['gross_amount_paise'] =
                    (existing['gross_amount_paise'] as int) + (rec['gross_amount_paise'] as int);
                existing['discount_paise'] =
                    (existing['discount_paise'] as int) + (rec['discount_paise'] as int);
                existing['refund_paise'] =
                    (existing['refund_paise'] as int) + (rec['refund_paise'] as int);
              }
            }
            await client.from('sales_transactions').upsert(
              dedupedByRef.values.toList(),
              onConflict: 'business_id,transaction_reference',
            );
            final txRepo = ref.read(transactionRepositoryProvider);
            for (final d in datesToRecalculate) {
              await txRepo.recalculateDailySummary(widget.businessId, d);
            }
          } else if (importType == 'daily_summary') {
            final dedupedByDate = <String, Map<String, dynamic>>{};
            for (final rec in mappedRecords) {
              dedupedByDate[rec['summary_date'] as String] = rec;
            }
            await client.from('daily_summaries').upsert(
              dedupedByDate.values.toList(),
              onConflict: 'business_id,summary_date',
            );
          } else if (importType == 'products' || importType == 'expenses') {
            await client.from(importType).insert(mappedRecords);
          } else {
            await client.from('data_imports').update({
              'status': 'failed',
              'success_count': 0,
              'error_count': _parsedCsvRows.length,
            }).eq('id', importId);
            throw StateError(
              'Import type "$importType" is staged for Phase 2 schema migration and is not writable yet.',
            );
          }
        }

        final errorCount = _parsedCsvRows.length - mappedRecords.length;
        final importStatus = mappedRecords.isEmpty
            ? 'failed'
            : (errorCount > 0 ? 'partial' : 'completed');

        await client.from('data_imports').update({
          'status': importStatus,
          'success_count': mappedRecords.length,
          'error_count': errorCount,
        }).eq('id', importId);

        await AuditLogService.record(
          businessId: widget.businessId,
          action: 'import',
          entityType: 'data_import',
          entityId: importId,
          newValues: {
            'file_name': _selectedFile?.name,
            'import_type': importType,
            'imported_rows': mappedRecords.length,
          },
          reason: 'Imported $importType CSV (${mappedRecords.length} records)',
        );

        ref.invalidate(importHistoryProvider(widget.businessId));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Import completed: ${mappedRecords.length} records imported'),
              backgroundColor: AppColors.success,
            ),
          );
          context.go('/admin/businesses/${widget.businessId}/imports');
        }
        return;
      }

      if (_importRecord == null) return;
      final result = await ref.read(dataUploadProvider.notifier).startImport(
        _importRecord!.id,
        _columnMapping,
      );

      result.fold(
        (final failure) {
          setState(() {
            _errorMessage = failure.message;
            _isProcessing = false;
          });
        },
        (final import) {
          ref.invalidate(importHistoryProvider(widget.businessId));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Import completed: ${import.successCount} records imported'),
                backgroundColor: AppColors.success,
              ),
            );
            context.go('/admin/businesses/${widget.businessId}/imports');
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _showQuickDailyEntryDialog() async {
    var selectedDate = DateTime.now();
    final grossCtrl = TextEditingController();
    final ordersCtrl = TextEditingController();
    final discCtrl = TextEditingController(text: '0');
    final refundCtrl = TextEditingController(text: '0');
    final customersCtrl = TextEditingController();
    var isSaving = false;
    String? dialogErr;

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => StatefulBuilder(
        builder: (final ctx, final setDialogState) => AlertDialog(
          title: const Text('Enter Daily Business Data'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) setDialogState(() => selectedDate = picked);
                        },
                  icon: const Icon(Icons.calendar_today),
                  label: Text('Date: ${selectedDate.toIso8601String().split('T').first}'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: grossCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Gross Sales (₹) *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ordersCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total Orders *'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: discCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Discounts (₹)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: refundCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Refunds (₹)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: customersCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Customers (optional)'),
                ),
                if (dialogErr != null) ...[
                  const SizedBox(height: 8),
                  Text(dialogErr!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final gross = double.tryParse(grossCtrl.text.trim());
                      final orders = int.tryParse(ordersCtrl.text.trim());
                      final disc = double.tryParse(discCtrl.text.trim()) ?? 0;
                      final refund = double.tryParse(refundCtrl.text.trim()) ?? 0;
                      final customers = int.tryParse(customersCtrl.text.trim());

                      if (gross == null || gross < 0) {
                        setDialogState(() => dialogErr = 'Enter valid non-negative Gross Sales.');
                        return;
                      }
                      if (orders == null || orders < 0) {
                        setDialogState(() => dialogErr = 'Enter valid non-negative Total Orders.');
                        return;
                      }
                      if (disc < 0 || refund < 0 || (disc + refund) > gross) {
                        setDialogState(() => dialogErr = 'Discounts + Refunds cannot exceed Gross Sales.');
                        return;
                      }

                      setDialogState(() {
                        isSaving = true;
                        dialogErr = null;
                      });
                      try {
                        final grossPaise = (gross * 100).round();
                        final discPaise = (disc * 100).round();
                        final refundPaise = (refund * 100).round();
                        final netPaise = grossPaise - discPaise - refundPaise;
                        final dateStr = selectedDate.toIso8601String().split('T').first;

                        await Supabase.instance.client.from('daily_summaries').upsert({
                          'business_id': widget.businessId,
                          'summary_date': dateStr,
                          'total_sales_paise': grossPaise,
                          'total_orders': orders,
                          'total_discounts_paise': discPaise,
                          'total_refunds_paise': refundPaise,
                          'net_sales_paise': netPaise,
                          if (customers != null) 'total_customers': customers,
                          'data_completeness': 'complete',
                          'calculated_at': DateTime.now().toIso8601String(),
                        }, onConflict: 'business_id,summary_date');

                        await AuditLogService.record(
                          businessId: widget.businessId,
                          action: 'create',
                          entityType: 'daily_summary',
                          newValues: {'date': dateStr, 'net_sales_paise': netPaise, 'orders': orders},
                          reason: 'Admin manual daily data entry',
                        );

                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Daily data saved for $dateStr (visible on Shopkeeper dashboard)!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } on Exception catch (e) {
                        setDialogState(() {
                          dialogErr = e.toString().replaceFirst('Exception: ', '');
                          isSaving = false;
                        });
                      }
                    },
              child: Text(isSaving ? 'Saving...' : 'Save Daily Data'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFixRowDialog(final int rowIndex) async {
    if (rowIndex < 0 || rowIndex >= _parsedCsvRows.length) return;
    final row = Map<String, dynamic>.from(_parsedCsvRows[rowIndex]);
    final mappedKeys = _columnMapping.keys.toList();
    final controllers = <String, TextEditingController>{
      for (final col in mappedKeys) col: TextEditingController(text: row[col]?.toString() ?? ''),
    };

    await showDialog<void>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: Text('Correct Row ${rowIndex + 1}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: mappedKeys.map((final col) {
              final target = _columnMapping[col] ?? '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: controllers[col],
                  decoration: InputDecoration(
                    labelText: '$col → $target',
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              for (final entry in controllers.entries) {
                _parsedCsvRows[rowIndex][entry.key] = entry.value.text.trim();
              }
              final (errors, warnings) = _validateRowsWithMapping(
                _parsedCsvRows,
                _columnMapping,
                _selectedImportType ?? 'sales_transactions',
              );
              setState(() {
                _preview = _preview!.copyWith(
                  rows: _parsedCsvRows.take(20).toList(),
                  errors: errors,
                  warnings: warnings,
                );
              });
              Navigator.pop(dialogCtx);
            },
            child: const Text('Apply Fix'),
          ),
        ],
      ),
    );
  }

  List<String> _getTargetFields() {
    switch (_selectedImportType) {
      case 'sales_transactions':
        return ['transaction_reference', 'transaction_date', 'transaction_time', 'gross_amount_paise', 'discount_paise', 'refund_paise', 'payment_method'];
      case 'products':
        return ['product_name', 'category', 'selling_price_paise', 'unit_cost_paise', 'status'];
      case 'expenses':
        return ['expense_category', 'expense_date', 'amount_paise', 'description'];
      case 'daily_summary':
        return ['summary_date', 'total_sales_paise', 'total_orders', 'total_discounts_paise', 'total_refunds_paise', 'net_sales_paise', 'total_customers', 'data_completeness'];
      case 'inventory':
        return ['product_name', 'category', 'quantity', 'unit_cost_paise', 'reorder_level'];
      case 'customers':
        return ['customer_name', 'phone', 'email', 'address', 'loyalty_points'];
      case 'services':
        return ['service_name', 'category', 'price_paise', 'selling_price_paise', 'unit_cost_paise', 'duration_minutes', 'status', 'description'];
      case 'memberships':
        return ['member_name', 'phone', 'plan_type', 'start_date', 'end_date', 'status'];
      case 'custom':
        final customFields = _customFieldsController.text
            .split(',')
            .map((final s) => s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_'))
            .where((final s) => s.isNotEmpty)
            .toList();
        final fileHeaders = _preview?.headers ?? const <String>[];
        return <String>{...customFields, ...fileHeaders}.toList();
      default:
        return [];
    }
  }

  bool _isFieldRequired(final String field) {
    final required = _requiredColumns[_selectedImportType ?? ''] ?? [];
    return required.contains(field);
  }

  String _getFieldType(final String field) {
    const types = {
      'transaction_reference': 'string',
      'transaction_date': 'date',
      'transaction_time': 'time',
      'gross_amount_paise': 'integer (paise)',
      'discount_paise': 'integer (paise)',
      'refund_paise': 'integer (paise)',
      'payment_method': 'string',
      'product_id': 'uuid',
      'product_name': 'string',
      'category': 'string',
      'quantity': 'integer',
      'unit_price_paise': 'integer (paise)',
      'selling_price_paise': 'integer (paise)',
      'unit_cost_paise': 'integer (paise)',
      'status': 'enum',
      'expense_category': 'string',
      'expense_date': 'date',
      'amount_paise': 'integer (paise)',
      'description': 'string',
      'summary_date': 'date',
      'total_sales_paise': 'integer (paise)',
      'total_orders': 'integer',
      'total_discounts_paise': 'integer (paise)',
      'total_refunds_paise': 'integer (paise)',
      'net_sales_paise': 'integer (paise)',
      'total_customers': 'integer',
      'data_completeness': 'enum',
      'reorder_level': 'integer',
      'customer_name': 'string',
      'phone': 'string',
      'email': 'string',
      'address': 'string',
      'loyalty_points': 'integer',
      'service_name': 'string',
      'price_paise': 'integer (paise)',
      'duration_minutes': 'integer',
      'member_name': 'string',
      'plan_type': 'string',
      'start_date': 'date',
      'end_date': 'date',
    };
    return types[field] ?? 'string';
  }

  String _formatImportType(final String type) {
    switch (type) {
      case 'sales_transactions': return 'Sales Transactions';
      case 'daily_summary': return 'Daily Summary';
      case 'products': return 'Products / Menu';
      case 'expenses': return 'Expenses';
      case 'inventory': return 'Inventory';
      case 'customers': return 'Customers';
      case 'services': return 'Services (Salon only)';
      case 'memberships': return 'Memberships';
      case 'custom': return 'Customize (Custom Type)';
      default: return type.capitalize;
    }
  }

  String _formatFieldName(final String field) {
    return field.replaceAll('_', ' ').split(' ').map((final w) => w.capitalize).join(' ');
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: color.withValues( alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: color.withValues( alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ErrorItem extends StatelessWidget {
  final ValidationErrorModel error;
  final VoidCallback? onFix;

  const _ErrorItem({required this.error, this.onFix});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues( alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.danger.withValues( alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: AppColors.danger, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Row ${error.rowIndex + 1} • ${error.field}',
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.danger),
                ),
                Text(error.message, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (error.value != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                error.value.toString(),
                style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace', color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          if (onFix != null)
            TextButton.icon(
              onPressed: onFix,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Fix'),
            ),
        ],
      ),
    );
  }
}

class _WarningItem extends StatelessWidget {
  final ValidationWarningModel warning;
  final VoidCallback? onFix;

  const _WarningItem({required this.warning, this.onFix});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues( alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.warning.withValues( alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.warning, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Row ${warning.rowIndex + 1} • ${warning.field}',
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.warning),
                ),
                Text(warning.message, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (onFix != null)
            TextButton.icon(
              onPressed: onFix,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Fix'),
            ),
        ],
      ),
    );
  }
}