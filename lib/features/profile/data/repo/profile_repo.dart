import 'package:alsaqr/features/profile/data/models/profile_stat.dart';

abstract class ProfileStatsRepository {
  Future<ProfileStat> getFoundPlatesCount();
}
