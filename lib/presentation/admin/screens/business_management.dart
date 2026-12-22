import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/dimensions.dart';
import '../../../../data/models/business_model.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/shared/widgets/common_components.dart';
import '../../../../presentation/shared/widgets/error_states.dart';
import '../../../../presentation/shared/widgets/loading_states.dart';
import '../widgets/admin_business_search_bar.dart';

class BusinessManagementScreen extends ConsumerStatefulWidget {
  const BusinessManagementScreen({super.key});

  @override
  ConsumerState<BusinessManagementScreen> createState() => _BusinessManagementScreenState();
}

class _BusinessManagementScreenState extends ConsumerState<BusinessManagementScreen> {
  String _selectedStatus = 'all';
  String _selectedCategory = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      ref.read(businessManagementProvider.notifier).loadBusinesses();
    });
  }

  @override
  Widget build(final BuildContext context) {
    final businessesState = ref.watch(businessManagementProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header & Search
            _buildHeader(context, businessesState.valueOrNull ?? []),
            
            // Filter Tabs
            _buildFilterTabs(),
            
            // Business List
            Expanded(
              child: businessesState.when(
                data: (final businesses) => _buildBusinessList(context, businesses),
                loading: _buildLoadingState,
                error: (final error, final stack) => ErrorBanner(
                  message: 'Failed to load businesses: $error',
                  onRetry: () => ref.read(businessManagementProvider.notifier).loadBusinesses(),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/admin/businesses/create'),
        icon: const Icon(Icons.add_business),
        label: const Text('Add Business'),
      ),
    );
  }

  Widget _buildHeader(final BuildContext context, final List<BusinessModel> businesses) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Management',
                      style: (MediaQuery.sizeOf(context).width < 400
                              ? theme.textTheme.headlineSmall
                              : theme.textTheme.headlineMedium)
                          ?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Manage all registered businesses',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AdminBusinessSearchBar(
            businesses: businesses,
            selectedType: _selectedCategory,
            searchQuery: _searchQuery,
            onTypeChanged: (final type) => setState(() => _selectedCategory = type),
            onSearchChanged: (final query) => setState(() => _searchQuery = query),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final statuses = [
      ('all', 'All'),
      ('active', 'Active'),
      ('inactive', 'Inactive'),
      ('suspended', 'Suspended'),
    ];

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingMd),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (final _, final __) => const SizedBox(width: 8),
        itemBuilder: (final context, final index) {
          final (value, label) = statuses[index];
          final isSelected = _selectedStatus == value;
          
          return FilterChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (final _) => setState(() => _selectedStatus = value),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            labelStyle: TextStyle(
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      children: List.generate(10, (final _) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
        child: SkeletonLoader(
          width: double.infinity,
          height: 100,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      )),
    );
  }

  Widget _buildBusinessList(final BuildContext context, final List<BusinessModel> businesses) {
    // Apply filters
    var filtered = businesses;
    
    if (_selectedStatus != 'all') {
      filtered = filtered.where((final b) => b.status == _selectedStatus).toList();
    }

    if (_selectedCategory != 'all') {
      filtered = filtered
          .where((final b) => b.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((final b) => 
        b.businessName.toLowerCase().contains(query) ||
        b.ownerName?.toLowerCase().contains(query) == true ||
        b.displayAddress.toLowerCase().contains(query)
      ).toList();
    }

    if (filtered.isEmpty) {
      return EmptyState(
        title: _searchQuery.isNotEmpty ? 'No Matching Businesses' : 'No Businesses Found',
        message: _searchQuery.isNotEmpty 
            ? 'Try adjusting your search or filters'
            : 'Start by adding your first business',
        action: FilledButton.icon(
          onPressed: () => context.go('/admin/businesses/create'),
          icon: const Icon(Icons.add_business),
          label: const Text('Add Business'),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      itemCount: filtered.length,
      separatorBuilder: (final _, final __) => const SizedBox(height: AppDimensions.spacingMd),
      itemBuilder: (final context, final index) {
        final business = filtered[index];
        return BusinessCard(
          business: business,
          onTap: () => _showBusinessActions(context, business),
          onEdit: () => _showBusinessActions(context, business),
          onViewDashboard: () => context.go('/admin/businesses/${business.id}/dashboard'),
        );
      },
    );
  }

  void _showBusinessActions(final BuildContext context, final BusinessModel business) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (final context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('View Dashboard'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/dashboard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Business'),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog(context, business);
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: const Text('Upload Data'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/data-upload');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Data Editor'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/data-editor');
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment),
              title: const Text('Manage Reports'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/reports');
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Import History'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/imports');
              },
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Audit Logs'),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/businesses/${business.id}/audit-logs');
              },
            ),
            ListTile(
              leading: const Icon(Icons.mark_chat_unread_outlined),
              title: const Text('Copy Upload Reminder (WhatsApp / Email)'),
              subtitle: const Text('Consent-based client reminder template'),
              onTap: () {
                Navigator.pop(context);
                _showUploadInviteDialog(business);
              },
            ),
            const Divider(),
            if (business.isActive)
              ListTile(
                leading: const Icon(Icons.pause_circle, color: Colors.orange),
                title: const Text('Deactivate Business'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeactivate(context, business);
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.play_circle, color: Colors.green),
                title: const Text('Activate Business'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmActivate(context, business);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Business'),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, business);
              },
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showUploadInviteDialog(final BusinessModel business) {
    final msg =
        'Namaste ${business.ownerName ?? business.businessName}!\n'
        'This is your VyaparIQ reminder to share this week’s billing CSV/Excel file so your dashboard and monthly insights stay accurate.\n'
        'Reply STOP anytime to pause reminders. (Shared only with your consent for VyaparIQ analytics.)';
    showDialog<void>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: const Text('Upload Reminder Invite'),
        content: SelectableText(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: msg));
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reminder copied — send via WhatsApp or Email.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy Message'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(final BuildContext context, final BusinessModel business) {
    final nameController = TextEditingController(text: business.businessName);
    final categoryController = TextEditingController(text: business.category);
    final cityController = TextEditingController(text: business.city ?? '');
    final stateController = TextEditingController(text: business.state ?? '');

    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Edit Business'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Business Name'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: categoryController.text,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                  const DropdownMenuItem(value: 'cafe', child: Text('Café')),
                  const DropdownMenuItem(value: 'salon', child: Text('Salon')),
                  if (!const {'restaurant', 'cafe', 'salon'}.contains(business.category.toLowerCase()))
                    DropdownMenuItem(
                      value: business.category,
                      child: Text('${business.category.toUpperCase()} (Legacy)'),
                    ),
                ],
                onChanged: (final value) => categoryController.text = value ?? '',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: stateController,
                decoration: const InputDecoration(labelText: 'State'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).updateBusiness(business.id, {
                'business_name': nameController.text,
                'category': categoryController.text,
                'city': cityController.text,
                'state': stateController.text,
              });
              ref.read(businessManagementProvider.notifier).loadBusinesses();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeactivate(final BuildContext context, final BusinessModel business) {
    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Deactivate Business'),
        content: Text('Are you sure you want to deactivate "${business.businessName}"? The owner will not be able to access their dashboard.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).deactivateBusiness(business.id);
              ref.read(businessManagementProvider.notifier).loadBusinesses();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }

  void _confirmActivate(final BuildContext context, final BusinessModel business) {
    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Activate Business'),
        content: Text('Are you sure you want to activate "${business.businessName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).activateBusiness(business.id);
              ref.read(businessManagementProvider.notifier).loadBusinesses();
            },
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(final BuildContext context, final BusinessModel business) {
    showDialog(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Delete Business'),
        content: Text('This will permanently delete "${business.businessName}" and all its data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(businessManagementProvider.notifier).deleteBusiness(business.id);
              ref.read(businessManagementProvider.notifier).loadBusinesses();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}