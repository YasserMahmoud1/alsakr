import 'package:alsaqr/features/agent_plates/data/repo/agent_plates_repo.dart';
import 'package:alsaqr/features/agent_plates/data/service/agent_plates_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final agentPlatesServiceProvider = Provider<AgentPlatesService>((ref) {
  return AgentPlatesService(Supabase.instance.client);
});

final agentPlatesRepoProvider = Provider<AgentPlatesRepo>((ref) {
  return AgentPlatesRepo(ref.read(agentPlatesServiceProvider));
});
