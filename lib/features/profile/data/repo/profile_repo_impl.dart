import 'dart:async';

import 'package:alsaqr/features/profile/data/models/profile_stat.dart';
import 'package:alsaqr/features/profile/data/repo/profile_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseProfileStatsService implements ProfileStatsRepository {
  final SupabaseClient _client;

  SupabaseProfileStatsService(this._client);

  @override
  Future<ProfileStat> getFoundPlatesCount() async {
    final user = _client.auth.currentUser;
    if (user == null) return ProfileStat(foundPlates: 0);

    final res = await _client
        .from('user_found_plates_count')
        .select('found_count')
        .eq('user_id', user.id)
        .maybeSingle();

    if (res == null) return ProfileStat(foundPlates: 0);

    return ProfileStat.fromJson(res);
  }
}
