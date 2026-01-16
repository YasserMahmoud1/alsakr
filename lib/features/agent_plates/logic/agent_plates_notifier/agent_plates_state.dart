import 'package:alsaqr/features/agent_plates/data/models/agent_model/agent_model.dart';
import 'package:alsaqr/features/agent_plates/data/models/agent_plate_model/agent_plate_model.dart';

class AgentPlatesState {
  final bool isLoading;
  final String? errorMessage;
  final List<AgentPlate> plates;

  final List<AgentModel> agents;

  final bool hasMore;
  final bool isLoadingMore;

  const AgentPlatesState({
    this.isLoading = false,
    this.errorMessage,
    this.plates = const [],
    this.agents = const [],
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  factory AgentPlatesState.initial() {
    return const AgentPlatesState();
  }

  AgentPlatesState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<AgentPlate>? plates,
    List<AgentModel>? agents,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AgentPlatesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      plates: plates ?? this.plates,
      agents: agents ?? this.agents,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
