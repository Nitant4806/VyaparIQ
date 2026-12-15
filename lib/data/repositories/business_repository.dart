import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/business_model.dart';
import '../models/subscription_model.dart';

abstract class BusinessRepository {
  Future<Result<List<BusinessModel>>> getAllBusinesses({final String? status});
  Future<Result<BusinessModel>> getBusinessById(final String id);
  Future<Result<BusinessModel>> createBusiness(final BusinessModel business);
  Future<Result<BusinessModel>> updateBusiness(final String id, final Map<String, dynamic> updates);
  Future<Result<void>> deleteBusiness(final String id);
  Future<Result<void>> activateBusiness(final String id);
  Future<Result<void>> deactivateBusiness(final String id);
  Future<Result<BusinessModel>> getCurrentUserBusiness();
  Future<Result<List<BusinessModel>>> getBusinessesForUser(final String userId);
  Future<Result<SubscriptionModel>> getSubscription(final String businessId);
  Future<Result<SubscriptionModel>> updateSubscription(final String businessId, final Map<String, dynamic> updates);
}

class BusinessRepositoryImpl implements BusinessRepository {
  final SupabaseClient _client;
  
  BusinessRepositoryImpl(this._client);
  
  @override
  Future<Result<List<BusinessModel>>> getAllBusinesses({final String? status}) async {
    return runCatching(() async {
      var query = _client.from('businesses').select('''
        *,
        owner:users!owner_id(full_name),
        subscription:subscriptions(plan_name, end_date, subscription_status)
      ''');
      
      if (status != null) {
        query = query.eq('status', status);
      }
      
      final response = await query.order('created_at', ascending: false);
      
      return response.map(_mapBusiness).toList();
    });
  }
  
  @override
  Future<Result<BusinessModel>> getBusinessById(final String id) async {
    return runCatching(() async {
      final response = await _client
          .from('businesses')
          .select('''
            *,
            owner:users!owner_id(full_name),
            subscription:subscriptions(plan_name, end_date, subscription_status)
          ''')
          .eq('id', id)
          .maybeSingle();
      
      if (response == null) {
        throw const DataNotFoundException();
      }
      
      return _mapBusiness(response);
    });
  }
  
  @override
  Future<Result<BusinessModel>> createBusiness(final BusinessModel business) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();
      final effectiveOwnerId = business.ownerId.isNotEmpty ? business.ownerId : user.id;
      
      final businessData = business.toJson()
        ..remove('owner_name')
        ..remove('subscription_plan')
        ..remove('subscription_end_date')
        ..remove('subscription_active')
        ..remove('last_data_upload')
        ..remove('last_report_date')
        ..remove('id') // Remove id - database generates UUID
        ..['owner_id'] = effectiveOwnerId
        ..['created_at'] = DateTime.now().toIso8601String()
        ..['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await _client
          .from('businesses')
          .insert(businessData)
          .select()
          .single();
      
      // Create business membership for owner
      await _client.from('business_memberships').insert({
        'user_id': effectiveOwnerId,
        'business_id': response['id'],
        'role': 'owner',
        'status': 'active',
      });
      
      return _mapBusiness(response);
    });
  }
  
  @override
  Future<Result<BusinessModel>> updateBusiness(final String id, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await _client
          .from('businesses')
          .update(updates)
          .eq('id', id)
          .select()
          .single();
      
      return _mapBusiness(response);
    });
  }
  
  @override
  Future<Result<void>> deleteBusiness(final String id) async {
    return runCatching(() async {
      await _client.from('businesses').delete().eq('id', id);
    });
  }
  
  @override
  Future<Result<void>> activateBusiness(final String id) async {
    return runCatching(() async {
      await _client.from('businesses').update({'status': 'active'}).eq('id', id);
    });
  }
  
  @override
  Future<Result<void>> deactivateBusiness(final String id) async {
    return runCatching(() async {
      await _client.from('businesses').update({'status': 'inactive'}).eq('id', id);
    });
  }
  
  @override
  Future<Result<BusinessModel>> getCurrentUserBusiness() async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final membership = await _client
          .from('business_memberships')
          .select('business_id')
          .eq('user_id', user.id)
          .eq('status', 'active')
          .limit(1)
          .maybeSingle();

      final String? businessId;
      if (membership != null) {
        businessId = membership['business_id'] as String;
      } else {
        // Fallback: check if user is listed directly as owner_id on a business
        final owned = await _client
            .from('businesses')
            .select('id')
            .eq('owner_id', user.id)
            .limit(1)
            .maybeSingle();
        businessId = owned?['id'] as String?;
      }

      if (businessId == null) {
        throw const BusinessNotFoundException();
      }

      final result = await getBusinessById(businessId);
      return result.fold((final f) => throw f, (final b) => b);
    });
  }
  
  @override
  Future<Result<List<BusinessModel>>> getBusinessesForUser(final String userId) async {
    return runCatching(() async {
      final memberships = await _client
          .from('business_memberships')
          .select('business_id')
          .eq('user_id', userId)
          .eq('status', 'active');
      
      final businessIds = memberships.map((final m) => m['business_id'] as String).toList();
      
      if (businessIds.isEmpty) return [];
      
      final response = await _client
          .from('businesses')
          .select('''
            *,
            owner:users!owner_id(full_name),
            subscription:subscriptions(plan_name, end_date, subscription_status)
          ''')
          .inFilter('id', businessIds)
          .order('created_at', ascending: false);
      
      return response.map(_mapBusiness).toList();
    });
  }
  
  @override
  Future<Result<SubscriptionModel>> getSubscription(final String businessId) async {
    return runCatching(() async {
      final response = await _client
          .from('subscriptions')
          .select()
          .eq('business_id', businessId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      
      if (response == null) {
        throw const DataNotFoundException();
      }
      
      return SubscriptionModel.fromJson(response);
    });
  }
  
  @override
  Future<Result<SubscriptionModel>> updateSubscription(final String businessId, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      final sanitizedUpdates = Map<String, dynamic>.from(updates)
        ..['updated_at'] = DateTime.now().toIso8601String();

      final existing = await _client
          .from('subscriptions')
          .select('id')
          .eq('business_id', businessId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final Map<String, dynamic> response;
      if (existing != null) {
        response = await _client
            .from('subscriptions')
            .update(sanitizedUpdates)
            .eq('id', existing['id'] as String)
            .select()
            .single();
      } else {
        final now = DateTime.now();
        final todayStr = now.toIso8601String().split('T').first;
        final endStr = now.add(const Duration(days: 30)).toIso8601String().split('T').first;
        response = await _client
            .from('subscriptions')
            .insert({
              'business_id': businessId,
              'plan_name': 'starter',
              'start_date': todayStr,
              'end_date': endStr,
              'price_paise': 99900,
              ...sanitizedUpdates,
            })
            .select()
            .single();
      }

      return SubscriptionModel.fromJson(response);
    });
  }
  
  BusinessModel _mapBusiness(final Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>?;
    final subscriptionRaw = json['subscription'];
    final Map<String, dynamic>? subscription = subscriptionRaw is Map<String, dynamic>
        ? subscriptionRaw
        : (subscriptionRaw is List && subscriptionRaw.isNotEmpty
            ? subscriptionRaw.first as Map<String, dynamic>
            : null);

    // Ensure required fields have defaults if somehow null from DB
    final safeJson = Map<String, dynamic>.from(json)
      ..['id'] = json['id']?.toString() ?? ''
      ..['business_name'] = json['business_name']?.toString() ?? ''
      ..['category'] = json['category']?.toString() ?? ''
      ..['owner_id'] = json['owner_id']?.toString() ?? ''
      ..['created_at'] = json['created_at']?.toString() ?? DateTime.now().toIso8601String()
      ..['updated_at'] = json['updated_at']?.toString() ?? DateTime.now().toIso8601String();

    return BusinessModel.fromJson({
      ...safeJson,
      'owner_name': owner?['full_name']?.toString(),
      'subscription_plan': subscription?['plan_name']?.toString(),
      'subscription_end_date': subscription?['end_date']?.toString(),
      'subscription_active': subscription?['subscription_status'] == 'active',
    });
  }
}