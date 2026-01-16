import 'dart:async';

import 'package:alsaqr/features/profile/data/models/profile_stat.dart';
import 'package:alsaqr/features/profile/logic/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileStatNotifier extends AsyncNotifier<ProfileStat> {
  @override
  FutureOr<ProfileStat> build() {
    return _getStats();
  }

  Future<ProfileStat> _getStats() async {
    return ref.read(profileStatsProvider).getFoundPlatesCount();
  }

  // Optional: Add a method to refresh if needed
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getStats());
  }
}

final profileStatNotifierProvider =
    AsyncNotifierProvider<ProfileStatNotifier, ProfileStat>(
      ProfileStatNotifier.new,
    );
