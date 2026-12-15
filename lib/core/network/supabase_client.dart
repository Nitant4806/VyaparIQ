import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';

class SupabaseConfig {
  static SupabaseClient? _client;
  
  static SupabaseClient get client {
    if (_client == null) {
      throw StateError('Supabase not initialized. Call SupabaseConfig.initialize() first.');
    }
    return _client!;
  }
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
    _client = Supabase.instance.client;
  }
  
  // Auth helpers
  static GoTrueClient get auth => client.auth;
  static SupabaseQueryBuilder get db => client.from('businesses');
  
  // Storage
  static SupabaseStorageClient get storage => client.storage;
  
  // Functions
  static FunctionsClient get functions => client.functions;
  
  // Realtime
  static RealtimeClient get realtime => client.realtime;
  
  // Current user
  static User? get currentUser => auth.currentUser;
  
  static String? get currentUserId => currentUser?.id;
  
  static bool get isAuthenticated => currentUser != null;
  
  // Auth state stream
  static Stream<AuthState> get authStateChanges => auth.onAuthStateChange;
  
  // Sign out
  static Future<void> signOut() async {
    await auth.signOut();
  }
  
  // Reset password
  static Future<void> resetPassword(final String email) async {
    await auth.resetPasswordForEmail(email);
  }
  
  // Update password
  static Future<void> updatePassword(final String newPassword) async {
    await auth.updateUser(UserAttributes(password: newPassword));
  }
}

extension SupabaseClientExtensions on SupabaseClient {
  // Get business ID for current user (shopkeeper)
  Future<String?> getCurrentUserBusinessId() async {
    final userId = auth.currentUser?.id;
    if (userId == null) return null;
    
    final response = await from('business_memberships')
        .select('business_id')
        .eq('user_id', userId)
        .eq('status', 'active')
        .maybeSingle();
    
    return response?['business_id'] as String?;
  }
  
  // Check if user is admin
  Future<bool> isCurrentUserAdmin() async {
    final userId = auth.currentUser?.id;
    if (userId == null) return false;
    
    final response = await from('users')
        .select('role')
        .eq('id', userId)
        .maybeSingle();
    
    return response?['role'] == 'admin';
  }
  
  // Get user role
  Future<String?> getCurrentUserRole() async {
    final userId = auth.currentUser?.id;
    if (userId == null) return null;
    
    final response = await from('users')
        .select('role')
        .eq('id', userId)
        .maybeSingle();
    
    return response?['role'] as String?;
  }
}