import 'package:alsaqr/core/shared_prefs/shared_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return AuthService(Supabase.instance.client, prefs);
});

class AuthService {
  final SupabaseClient _supabase;
  final SharedPreferences _prefs;
  static const String draftCollectionIdKey = 'draft_collection_id';

  AuthService(this._supabase, this._prefs);

  // Helper to fetch and cache the draft collection ID
  Future<void> fetchAndCacheDraftCollectionId() async {
    try {
      final response = await _supabase.rpc('get_my_draft_collection_id');
      if (response != null) {
        await _prefs.setString(draftCollectionIdKey, response.toString());
      }
    } catch (e) {
      // Fail silently or log, as this shouldn't block the main auth flow
      debugPrint('Error fetching draft collection id: $e');
    }
  }

  // Getter for the cached ID
  String? get draftCollectionId => _prefs.getString(draftCollectionIdKey);

  // Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    if (response.session != null) {
      await fetchAndCacheDraftCollectionId();
    }

    return response;
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.session != null) {
      await fetchAndCacheDraftCollectionId();
    }

    return response;
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
    await _prefs.remove(draftCollectionIdKey);
  }

  // Get current session
  Session? get currentSession => _supabase.auth.currentSession;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Stream auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
