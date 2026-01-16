import 'package:alsaqr/features/agent_plates/data/models/agent_plates_check_enum/agent_plates_check_enum.dart';
import 'package:alsaqr/features/agent_plates/data/models/get_agent_plates_params/get_agent_plates_params.dart';
import 'package:alsaqr/features/agent_plates/logic/agent_plates_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'agent_plates_state.dart';

class AgentPlatesNotifier extends Notifier<AgentPlatesState> {
  @override
  AgentPlatesState build() {
    return const AgentPlatesState(isLoading: true);
  }

  static const int _limit = 50;

  Future<void> fetchAgentPlates({
    String? searchQuery,
    String? agent,
    bool isLoadMore = false,
  }) async {
    if (isLoadMore) {
      if (!state.hasMore || state.isLoadingMore) return;
      state = state.copyWith(isLoadingMore: true, errorMessage: null);
    } else {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    try {
      final service = ref.read(agentPlatesRepoProvider);
      // Calculate page number. Assuming 1-based indexing for 'getAgentPlates'.
      // If not loading more (i.e. refreshing or first load), start at page 1.
      // If loading more, calculate the next page based on current items.
      final page = isLoadMore ? (state.plates.length ~/ _limit) + 1 : 1;

      final newPlates = await service.getAgentPlates(
        params: GetAgentPlatesParams(
          page: page,
          pageSize: _limit,
          agent: agent,
          searchQuery: searchQuery,
          checked: AgentPlatesCheckEnum.all,
        ),
      );

      final hasMore = newPlates.length >= _limit;
      final updatedPlates = isLoadMore
          ? [...state.plates, ...newPlates]
          : newPlates;

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        plates: updatedPlates,
        hasMore: hasMore,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> fetchAgents() async {
    try {
      final service = ref.read(agentPlatesRepoProvider);
      final agents = await service.getUniqueAgents();
      state = state.copyWith(agents: agents);
    } catch (e, stackTrace) {
      debugPrint('Failed to fetch unique agents: $e');
      debugPrint('Stack trace: $stackTrace');
      // Keep the current agents list - don't crash the UI
    }
  }
}

final agentPlatesProvider =
    NotifierProvider<AgentPlatesNotifier, AgentPlatesState>(
      AgentPlatesNotifier.new,
    );
