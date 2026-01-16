import 'package:alsaqr/features/manage_plates/data/api/manage_plates_service.dart';
import 'package:alsaqr/features/manage_plates/data/repo/manage_plates_repo.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_notifier.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final managePlatesServiceProvider = Provider<ManagePlatesService>((ref) {
  return ManagePlatesService(Supabase.instance.client);
});

final managePlatesRepoProvider = Provider<ManagePlatesRepo>((ref) {
  return ManagePlatesRepo(ref.watch(managePlatesServiceProvider));
});

final managePlatesProvider =
    AsyncNotifierProvider<ManagePlatesNotifier, ManagePlatesState>(
      ManagePlatesNotifier.new,
    );
