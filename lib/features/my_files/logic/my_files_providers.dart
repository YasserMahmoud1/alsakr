import 'package:alsaqr/core/services/share_service.dart';
import 'package:alsaqr/features/my_files/data/api/my_files_service.dart';
import 'package:alsaqr/features/my_files/data/repo/my_files_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final myFilesServiceProvider = Provider<MyFilesService>((ref) {
  return MyFilesService(Supabase.instance.client);
});

final myFilesRepoProvider = Provider<MyFilesRepo>((ref) {
  return MyFilesRepo(
    ref.watch(myFilesServiceProvider),
    ref.watch(shareServiceProvider),
  );
});
