import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../data/services/audit_log_service.dart';
import '../../../../presentation/providers/admin_providers.dart';
import '../../../../presentation/shared/widgets/error_states.dart';

class CreateBusinessScreen extends ConsumerStatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  ConsumerState<CreateBusinessScreen> createState() => _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends ConsumerState<CreateBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerEmailController = TextEditingController();
  final _ownerPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _gstinController = TextEditingController();
  
  String _selectedCategory = 'restaurant';
  String _selectedPlan = 'starter';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _ownerNameController.dispose();
    _ownerEmailController.dispose();
    _ownerPhoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _gstinController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Business'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/businesses'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Business Info Section
              _buildSectionHeader('Business Information'),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Business Name *',
                  hintText: 'e.g., Keshav Kathiyawadi',
                  prefixIcon: Icon(Icons.business),
                ),
                validator: Validators.required,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                  DropdownMenuItem(value: 'salon', child: Text('Salon')),
                  DropdownMenuItem(value: 'spa', child: Text('Spa')),
                  DropdownMenuItem(value: 'gym', child: Text('Gym')),
                  DropdownMenuItem(value: 'retail', child: Text('Retail')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (final value) => setState(() => _selectedCategory = value ?? 'restaurant'),
                validator: Validators.required,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  hintText: 'Street address',
                  prefixIcon: Icon(Icons.home),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        prefixIcon: Icon(Icons.map),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _gstinController,
                decoration: const InputDecoration(
                  labelText: 'GSTIN (Optional)',
                  hintText: '29AAAAA0000A1Z5',
                  prefixIcon: Icon(Icons.receipt),
                ),
                textInputAction: TextInputAction.next,
              ),
              
              const SizedBox(height: AppDimensions.spacingLg),
              
              // Owner Info Section
              _buildSectionHeader('Owner Information'),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                'The owner will receive login credentials to access their dashboard.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _ownerNameController,
                decoration: const InputDecoration(
                  labelText: 'Owner Name *',
                  hintText: 'Full name of the business owner',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: Validators.required,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _ownerEmailController,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  hintText: 'owner@example.com',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              TextFormField(
                controller: _ownerPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone *',
                  hintText: '9876543210',
                  prefixIcon: Icon(Icons.phone),
                  prefixText: '+91 ',
                ),
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
              ),
              
              const SizedBox(height: AppDimensions.spacingLg),
              
              // Subscription Section
              _buildSectionHeader('Subscription Plan'),
              const SizedBox(height: AppDimensions.spacingMd),
              _buildPlanSelector(),
              
              const SizedBox(height: AppDimensions.spacingLg),
              
              // Error Message
              if (_errorMessage != null)
                ErrorBanner(
                  message: _errorMessage!,
                  onDismiss: () => setState(() => _errorMessage = null),
                ),
              
              const SizedBox(height: AppDimensions.spacingLg),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Create Business & Owner Account'),
                ),
              ),
              
              const SizedBox(height: AppDimensions.spacingMd),
              
              // Note
              Text(
                'Note: The owner will receive an email with login credentials. A secure password will be generated automatically.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(final String title) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Divider(
          color: AppColors.primaryTeal,
          thickness: 2,
          endIndent: MediaQuery.of(context).size.width * 0.7,
        ),
      ],
    );
  }

  Widget _buildPlanSelector() {
    final plans = [
      ('starter', 'Starter', 'Basic monthly report & dashboard', '₹999/mo', AppColors.info),
      ('growth', 'Growth', 'Daily analytics, product insights & recommendations', '₹2,499/mo', AppColors.primaryTeal),
      ('premium', 'Premium', 'Advanced profitability, custom analysis & priority support', '₹4,999/mo', AppColors.warning),
    ];

    return Column(
      children: plans.map((final plan) {
        final (value, name, description, price, color) = plan;
        final isSelected = _selectedPlan == value;
        
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
          child: InkWell(
            onTap: () => setState(() => _selectedPlan = value),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(
                  color: isSelected ? color : Theme.of(context).colorScheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
                color: isSelected ? color.withValues( alpha: 0.05) : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? color : Theme.of(context).colorScheme.outlineVariant,
                        width: 2,
                      ),
                      color: isSelected ? color : Colors.transparent,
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
                        Row(
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected ? color : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              price,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final businessName = _nameController.text.trim();
    final ownerName = _ownerNameController.text.trim();
    final ownerEmail = _ownerEmailController.text.trim();
    final ownerPhone = _ownerPhoneController.text.trim().isEmpty
        ? null
        : _ownerPhoneController.text.trim();
    final address = _addressController.text.trim().isEmpty
        ? null
        : _addressController.text.trim();
    final city = _cityController.text.trim().isEmpty
        ? null
        : _cityController.text.trim();
    final state = _stateController.text.trim().isEmpty
        ? null
        : _stateController.text.trim();
    final pricePaise = _getPlanPrice(_selectedPlan);

    try {
      final client = Supabase.instance.client;
      final currentUser = client.auth.currentUser;
      if (currentUser == null) throw const SessionExpiredException();

      Map<String, dynamic>? result;

      // Primary path: RPC that links an already-registered Supabase Auth user
      // by email without needing a deployed Edge Function.
      try {
        final rpcData = await client.rpc(
          'admin_create_business_for_owner',
          params: {
            'p_business_name': businessName,
            'p_category': _selectedCategory,
            'p_owner_name': ownerName,
            'p_owner_email': ownerEmail,
            'p_owner_phone': ownerPhone,
            'p_address': address,
            'p_city': city,
            'p_state': state,
            'p_plan_name': _selectedPlan,
            'p_price_paise': pricePaise,
          },
        );
        if (rpcData is Map<String, dynamic>) {
          result = rpcData;
        }
      } on PostgrestException catch (rpcError) {
        final msg = rpcError.message;
        // If user is not registered yet, try Edge Function if deployed.
        if (msg.contains('USER_NOT_FOUND')) {
          try {
            final response = await client.functions.invoke(
              'create-shopkeeper',
              body: {
                'business_name': businessName,
                'category': _selectedCategory,
                'owner_name': ownerName,
                'owner_email': ownerEmail,
                'owner_phone': ownerPhone,
                'address': address,
                'city': city,
                'state': state,
                'plan_name': _selectedPlan,
                'price_paise': pricePaise,
              },
            );
            if (response.data is Map<String, dynamic>) {
              result = response.data as Map<String, dynamic>;
            }
          } catch (_) {
            throw Exception(
              'No registered Supabase user found for "$ownerEmail". '
              'Create the user first in Supabase Dashboard -> Authentication -> Users, then submit again.',
            );
          }
        } else if (msg.contains('Could not find the function') ||
            rpcError.code == 'PGRST202') {
          throw Exception(
            'Database function "admin_create_business_for_owner" is not installed yet. '
            'Run supabase/migrations/20241202000002_admin_create_business_rpc.sql in Supabase SQL Editor.',
          );
        } else {
          rethrow;
        }
      }

      if (result != null && result['success'] == true) {
        await AuditLogService.record(
          businessId: result['business_id']?.toString(),
          action: 'create',
          entityType: 'business',
          entityId: result['business_id']?.toString(),
          newValues: {'business_name': businessName, 'category': _selectedCategory, 'owner_email': ownerEmail},
          reason: 'Created business and linked owner',
        );
        await ref.read(businessManagementProvider.notifier).loadBusinesses();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Business "$businessName" created and linked to $ownerEmail!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.go('/admin/businesses');
        }
      } else {
        final errMsg = (result?['error']) ??
            'Failed to create business and shopkeeper account.';
        setState(() {
          _errorMessage = errMsg.toString();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  int _getPlanPrice(final String plan) {
    switch (plan) {
      case 'starter': return 99900; // ₹999 in paise
      case 'growth': return 249900; // ₹2,499 in paise
      case 'premium': return 499900; // ₹4,999 in paise
      default: return 99900;
    }
  }
}