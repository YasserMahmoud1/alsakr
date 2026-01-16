import 'package:alsaqr/features/profile/data/repo/profile_repo.dart';
import 'package:alsaqr/features/profile/data/repo/profile_repo_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profileStatsProvider = Provider<ProfileStatsRepository>((ref) {
  return SupabaseProfileStatsService(Supabase.instance.client);
});