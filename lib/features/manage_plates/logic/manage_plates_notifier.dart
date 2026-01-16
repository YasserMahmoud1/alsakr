import 'dart:async';

import 'package:alsaqr/features/manage_plates/data/models/add_plate_request_model/add_plate_request_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/found_plate_model/found_plate_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/matched_plate_event/matched_plate_event.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_providers.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

class ManagePlatesNotifier extends AsyncNotifier<ManagePlatesState> {
  String? _collectionId;
  StreamSubscription<MatchedPlateEvent>? _realtimeSubscription;

  // Request versioning for async safety
  // Increments every time collectionId changes (discard/save/load)
  int _requestVersion = 0;

  // Cache for enrichment
  final Map<String, Map<String, dynamic>> _plateCache = {};
  final Map<String, Map<String, dynamic>> _agentCache = {};

  @override
  FutureOr<ManagePlatesState> build() {
    ref.onDispose(() {
      debugPrint('ManagePlates: Disposing notifier, cancelling subscriptions');
      _realtimeSubscription?.cancel();
      _realtimeSubscription = null;
    });
    return const ManagePlatesState();
  }

  Future<void> loadPlates(String collectionId) async {
    // Increment version to invalidate any in-flight requests
    _requestVersion++;
    final requestVersion = _requestVersion;

    debugPrint(
      'ManagePlates: loadPlates START - collectionId: $collectionId, version: $requestVersion',
    );

    // Cancel old subscription immediately
    await _realtimeSubscription?.cancel();
    _realtimeSubscription = null;

    _collectionId = collectionId;
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      // Check if this request is still valid
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadPlates ABORTED - stale request (version $requestVersion != $_requestVersion)',
        );
        throw Exception('Stale request');
      }

      debugPrint(
        'ManagePlates: loadPlates - calling RPC with collectionId: $collectionId',
      );
      final repo = ref.read(managePlatesRepoProvider);

      // Start subscription
      await _subscribeToRealtime(collectionId, requestVersion);

      final response = await repo.getManagePlatesInitial(collectionId);

      // Final version check before returning
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadPlates ABORTED - stale response (version $requestVersion != $_requestVersion)',
        );
        throw Exception('Stale response');
      }

      debugPrint(
        'ManagePlates: loadPlates SUCCESS - loaded ${response.plates.length} plates, ${response.found.length} found',
      );

      return ManagePlatesState(
        plates: response.plates,
        foundPlates: response.found,
        platesCursor: response.next.platesBefore,
        foundPlatesCursor: response.next.foundBefore,
      );
    });

    // Extract found plates to enrich
    if (state.hasValue && state.value != null) {
      _enrichList(state.value!.foundPlates, requestVersion);
    }
  }

  /// Refreshes the current collection data
  Future<void> refresh() async {
    if (_collectionId != null) {
      await loadPlates(_collectionId!);
    }
  }

  Future<void> loadMorePlates() async {
    if (_collectionId == null || state.value == null) {
      debugPrint(
        'ManagePlates: loadMorePlates SKIPPED - no collectionId or state',
      );
      return;
    }
    if (state.value!.isLoadingMorePlates || state.value!.platesCursor == null) {
      debugPrint(
        'ManagePlates: loadMorePlates SKIPPED - already loading or no cursor',
      );
      return;
    }

    final requestVersion = _requestVersion;
    final collectionId = _collectionId!;

    debugPrint(
      'ManagePlates: loadMorePlates START - collectionId: $collectionId, version: $requestVersion',
    );

    final currentState = state.value!;
    state = AsyncValue.data(currentState.copyWith(isLoadingMorePlates: true));

    try {
      // Check version before RPC
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadMorePlates ABORTED - stale request (version $requestVersion != $_requestVersion)',
        );
        return;
      }

      debugPrint(
        'ManagePlates: loadMorePlates - calling RPC with collectionId: $collectionId',
      );
      final repo = ref.read(managePlatesRepoProvider);
      final response = await repo.getManagePlatesMore(
        collectionId,
        currentState.platesCursor!,
      );

      // Check version before mutating state
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadMorePlates ABORTED - stale response (version $requestVersion != $_requestVersion)',
        );
        return;
      }

      final newPlates = [...response.items, ...currentState.plates];

      final ids = <String>{};
      final deduped = <PlateModel>[];
      for (var item in newPlates) {
        if (ids.add(item.id)) deduped.add(item);
      }

      debugPrint(
        'ManagePlates: loadMorePlates SUCCESS - loaded ${response.items.length} more plates',
      );

      state = AsyncValue.data(
        currentState.copyWith(
          plates: deduped,
          platesCursor: response.nextBefore,
          isLoadingMorePlates: false,
        ),
      );
    } catch (e) {
      debugPrint('ManagePlates: loadMorePlates ERROR - $e');
      state = AsyncValue.data(
        currentState.copyWith(isLoadingMorePlates: false),
      );
    }
  }

  Future<void> loadMoreFound() async {
    if (_collectionId == null || state.value == null) {
      debugPrint(
        'ManagePlates: loadMoreFound SKIPPED - no collectionId or state',
      );
      return;
    }
    if (state.value!.isLoadingMoreFound ||
        state.value!.foundPlatesCursor == null) {
      debugPrint(
        'ManagePlates: loadMoreFound SKIPPED - already loading or no cursor',
      );
      return;
    }

    final requestVersion = _requestVersion;
    final collectionId = _collectionId!;

    debugPrint(
      'ManagePlates: loadMoreFound START - collectionId: $collectionId, version: $requestVersion',
    );

    final currentState = state.value!;
    state = AsyncValue.data(currentState.copyWith(isLoadingMoreFound: true));

    try {
      // Check version before RPC
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadMoreFound ABORTED - stale request (version $requestVersion != $_requestVersion)',
        );
        return;
      }

      debugPrint(
        'ManagePlates: loadMoreFound - calling RPC with collectionId: $collectionId',
      );
      final repo = ref.read(managePlatesRepoProvider);
      final response = await repo.getManageFoundMore(
        collectionId,
        currentState.foundPlatesCursor!,
      );

      // Check version before mutating state
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: loadMoreFound ABORTED - stale response (version $requestVersion != $_requestVersion)',
        );
        return;
      }

      final newFound = [...currentState.foundPlates, ...response.items];

      final ids = <String>{};
      final deduped = <FoundPlateModel>[];
      for (var item in newFound) {
        if (ids.add(item.id)) deduped.add(item);
      }

      debugPrint(
        'ManagePlates: loadMoreFound SUCCESS - loaded ${response.items.length} more found plates',
      );

      state = AsyncValue.data(
        currentState.copyWith(
          foundPlates: deduped,
          foundPlatesCursor: response.nextBefore,
          isLoadingMoreFound: false,
        ),
      );

      // Enrich new items
      _enrichList(response.items, requestVersion);
    } catch (e) {
      debugPrint('ManagePlates: loadMoreFound ERROR - $e');
      state = AsyncValue.data(currentState.copyWith(isLoadingMoreFound: false));
    }
  }

  Future<void> addPlate({
    required String plateNumber,
    required double longitude,
    required double latitude,
  }) async {
    if (_collectionId == null) return;

    final currentState = state.value;
    if (currentState == null) return;

    // Optimistic Update
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempPlate = PlateModel(
      id: tempId,
      plateNumber: plateNumber,
      type: '',
      locationLat: latitude,
      locationLong: longitude,
      createdAt: DateTime.now().toIso8601String(),
      isOptimistic: true,
    );

    // Append temp plate to end immediately
    final optimisticPlates = [...currentState.plates, tempPlate];
    state = AsyncValue.data(currentState.copyWith(plates: optimisticPlates));

    try {
      final repo = ref.read(managePlatesRepoProvider);
      final request = AddPlateRequestModel(
        plateNumber: plateNumber,
        collectionId: _collectionId!,
        longitude: longitude,
        latitude: latitude,
      );

      final newPlate = await repo.addPlate(request);

      // Refresh state from current (it might have changed during await, though unlikely with Riverpod sequentially?)
      // Safe to read current state or reuse optimistic list minus temp?
      // Better to read fresh just in case.
      final freshState = state.value ?? currentState;

      // Remove temp plate
      var platesList = freshState.plates.where((p) => p.id != tempId).toList();

      // Logic: "delete the old instance"
      // If newPlate.id exists in the list (e.g. at older position), remove it.
      // So effectively we move it to the end (new position).
      platesList.removeWhere((p) => p.id == newPlate.id);

      // Append real plate
      platesList.add(newPlate);

      state = AsyncValue.data(freshState.copyWith(plates: platesList));
    } catch (e) {
      // Revert on error
      final freshState = state.value ?? currentState;
      final platesList = freshState.plates
          .where((p) => p.id != tempId)
          .toList();
      state = AsyncValue.data(freshState.copyWith(plates: platesList));
      // Re-throw or handle? Ideally show snackbar but notifier can't.
      // The state change (revert) is the feedback that it failed.
    }
  }

  Future<void> updatePlateNumber(
    String plateId,
    String newPlateNumber,
    double latitude,
    double longitude,
  ) async {
    final currentState = state.value;
    if (currentState == null) return;

    // Find original plate to revert if needed
    final originalIndex = currentState.plates.indexWhere(
      (p) => p.id == plateId,
    );
    if (originalIndex == -1) return;
    final originalPlate = currentState.plates[originalIndex];

    // Optimistic Update
    final optimisticList = [...currentState.plates];
    optimisticList[originalIndex] = originalPlate.copyWith(
      plateNumber: newPlateNumber,
      isOptimistic: true,
    );
    state = AsyncValue.data(currentState.copyWith(plates: optimisticList));

    try {
      final repo = ref.read(managePlatesRepoProvider);
      await repo.updatePlateNumber(
        plateId,
        newPlateNumber,
        latitude,
        longitude,
      );

      // On Success: Clear isOptimistic, keep new data
      final freshState = state.value ?? currentState;
      final successList = freshState.plates.map((plate) {
        if (plate.id == plateId) {
          return plate.copyWith(
            isOptimistic: false,
            plateNumber: newPlateNumber,
          );
        }
        return plate;
      }).toList();

      state = AsyncValue.data(freshState.copyWith(plates: successList));
    } catch (e) {
      // Revert on error
      final freshState = state.value ?? currentState;
      final revertedList = freshState.plates.map((plate) {
        if (plate.id == plateId) return originalPlate;
        return plate;
      }).toList();
      state = AsyncValue.data(freshState.copyWith(plates: revertedList));
    }
  }

  Future<void> updatePlateType(String plateId, String newType) async {
    final currentState = state.value;
    if (currentState == null) return;

    try {
      final repo = ref.read(managePlatesRepoProvider);
      await repo.updatePlateType(plateId, newType);

      final updatedPlates = currentState.plates.map((plate) {
        if (plate.id == plateId) {
          return PlateModel(
            id: plate.id,
            plateNumber: plate.plateNumber,
            type: newType,
            locationLong: plate.locationLong,
            locationLat: plate.locationLat,
            createdAt: plate.createdAt,
          );
        }
        return plate;
      }).toList();

      state = AsyncValue.data(currentState.copyWith(plates: updatedPlates));
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deletePlate(String plateId) async {
    final currentState = state.value;
    if (currentState == null) return;

    try {
      final repo = ref.read(managePlatesRepoProvider);
      await repo.deletePlate(plateId);

      // Identify plate number to remove from found list if needed
      final plateToDelete = currentState.plates.firstWhere(
        (p) => p.id == plateId,
        orElse: () => PlateModel(
          id: '',
          plateNumber: '',
          locationLat: 0,
          locationLong: 0,
          createdAt: DateTime.now().toIso8601String(),
          type: '',
        ),
      );

      // Update local state
      final updatedPlates = currentState.plates
          .where((p) => p.id != plateId)
          .toList();

      // Best effort removal from found list if matched
      final updatedFound = currentState.foundPlates
          .where(
            (f) =>
                f.plateId != plateId &&
                (plateToDelete.id.isEmpty ||
                    f.plateNumber != plateToDelete.plateNumber),
          )
          .toList();

      state = AsyncValue.data(
        currentState.copyWith(plates: updatedPlates, foundPlates: updatedFound),
      );
    } catch (e) {
      // Handle error
    }
  }

  /// Subscribes to realtime changes for the current collection
  Future<void> _subscribeToRealtime(
    String collectionId,
    int requestVersion,
  ) async {
    await _realtimeSubscription?.cancel();
    _realtimeSubscription = null;

    final repo = ref.read(managePlatesRepoProvider);
    debugPrint(
      'ManagePlates: Subscribing to matched_plates for $collectionId (version: $requestVersion)',
    );
    _realtimeSubscription = repo.matchedPlatesStream(collectionId).listen((
      event,
    ) {
      // Check if this subscription is still valid
      if (_requestVersion != requestVersion) {
        debugPrint(
          'ManagePlates: Realtime event IGNORED - stale subscription (version $requestVersion != $_requestVersion)',
        );
        return;
      }

      debugPrint(
        'ManagePlates: Event received ${event.plateNumber} (${event.id})',
      );
      _handleRealtimeEvent(event);
    }, onError: (e) => debugPrint('ManagePlates: Realtime stream error: $e'));
  }

  void _handleRealtimeEvent(MatchedPlateEvent event) {
    // If state is not loaded, we can't really do much or might loose data if we just return.
    // However, since we subscribe inside loadPlates, state should be at least loading or data.
    // If loading, we might want to wait? simplified: check value.
    final currentState = state.value;
    if (currentState == null) return;

    List<FoundPlateModel> updatedFound = [...currentState.foundPlates];
    final existingIndex = updatedFound.indexWhere((f) => f.id == event.id);

    // Create base item from event
    final newItem = FoundPlateModel(
      id: event.id,
      plateId: event.plateId,
      collectionId: event.collectionId,
      plateNumber: event.plateNumber,
      matchedAt: event.matchedAt.toIso8601String(),
      agentPlateId: event.agentPlateId,
      // Initially null or placeholders
      agentName: null,
      agentType: null,
      chassisNumber: null,
      type: null,
      locationLat: null,
      locationLong: null,
    );

    if (existingIndex != -1) {
      // Remove old, insert new at top
      updatedFound.removeAt(existingIndex);
      updatedFound.insert(0, newItem);
    } else {
      updatedFound.insert(0, newItem);
    }

    state = AsyncValue.data(
      currentState.copyWith(
        foundPlates: updatedFound,
        highlightedFoundPlateId: event.plateId,
        unseenFoundCount: currentState.unseenFoundCount + 1,
      ),
    );

    // Enrich
    _enrichFoundPlate(event);
  }

  // Enrich a single event (Realtime)
  Future<void> _enrichFoundPlate(MatchedPlateEvent event) async {
    // Convert event to temp model to reuse generic enrichment
    final tempModel = FoundPlateModel(
      id: event.id,
      plateId: event.plateId,
      collectionId: event.collectionId,
      plateNumber: event.plateNumber,
      matchedAt: event.matchedAt.toIso8601String(),
      agentPlateId: event.agentPlateId,
    );
    await _enrichList([tempModel], _requestVersion);
  }

  /// Bulk enrichment for a list of found plates
  /// Fetches missing details from cache or API and updates the state
  Future<void> _enrichList(
    List<FoundPlateModel> items,
    int requestVersion,
  ) async {
    if (items.isEmpty) return;

    // Check version before starting
    if (_requestVersion != requestVersion) {
      debugPrint(
        'ManagePlates: _enrichList ABORTED - stale request (version $requestVersion != $_requestVersion)',
      );
      return;
    }

    final repo = ref.read(managePlatesRepoProvider);
    final currentState = state.value;
    if (currentState == null) return;

    // We will collect updates in a map to apply them in one go (or by chunks)
    // To avoid too many state updates, we fetch all data then update state once.

    // 1. Gather distinct IDs to fetch
    final plateIdsToFetch = <String>{};
    final agentIdsToFetch = <String>{};

    for (var item in items) {
      if (!_plateCache.containsKey(item.plateId)) {
        plateIdsToFetch.add(item.plateId);
      }
      if (item.agentPlateId != null &&
          !_agentCache.containsKey(item.agentPlateId!)) {
        agentIdsToFetch.add(item.agentPlateId!);
      }
    }

    // 2. Fetch missing data in parallel
    // NOTE: If list is huge, this might be too many requests.
    // But pagination limit is 20, so it's acceptable.

    await Future.wait([
      ...plateIdsToFetch.map((id) async {
        final data = await repo.getPlateDetails(id);
        if (data != null) _plateCache[id] = data;
      }),
      ...agentIdsToFetch.map((id) async {
        final data = await repo.getAgentDetails(id);
        if (data != null) _agentCache[id] = data;
      }),
    ]);

    // 3. Update State
    // We need to update *all* found plates in the state that match the IDs we have data for,
    // not just the ones passed in 'items', because there might be duplicates or we want to be thorough.

    // Refresh state reference in case it changed during await
    final freshState = state.value;
    if (freshState == null) return;

    // Final version check before mutating state
    if (_requestVersion != requestVersion) {
      debugPrint(
        'ManagePlates: _enrichList ABORTED - stale enrichment (version $requestVersion != $_requestVersion)',
      );
      return;
    }

    final updatedFound = freshState.foundPlates.map((f) {
      final plateData = _plateCache[f.plateId];
      final agentData = f.agentPlateId != null
          ? _agentCache[f.agentPlateId!]
          : null;

      // If no new data, return as is (optimization: checking if we actually need to update?)
      // But for simplicity, we just reconstruct if data is available to ensure it's fresh.
      // Or check if fields are missing.

      if (plateData == null && agentData == null) return f;

      return FoundPlateModel(
        id: f.id,
        plateId: f.plateId,
        collectionId: f.collectionId,
        plateNumber: f.plateNumber,
        matchedAt: f.matchedAt,
        agentPlateId: f.agentPlateId,
        agentName: agentData != null ? agentData['agent'] : f.agentName,
        agentType: agentData != null ? agentData['type'] : f.agentType,
        chassisNumber: agentData != null
            ? agentData['chassis_number']
            : f.chassisNumber,
        type: plateData != null ? plateData['type'] : f.type,
        locationLat: plateData != null ? plateData['latitude'] : f.locationLat,
        locationLong: plateData != null
            ? plateData['longitude']
            : f.locationLong,
      );
    }).toList();

    // Only update if something changed?
    // Since we created new objects, reference equality checks might fail,
    // but Riverpod/StateNotifier will notify listeners.
    state = AsyncValue.data(freshState.copyWith(foundPlates: updatedFound));
  }

  /// Marks all unseen found plates as seen
  void markFoundAsSeen() {
    final currentState = state.value;
    if (currentState == null) return;

    if (currentState.unseenFoundCount > 0 ||
        currentState.highlightedFoundPlateId != null) {
      state = AsyncValue.data(
        currentState.copyWith(
          unseenFoundCount: 0,
          highlightedFoundPlateId: null, // Clear highlight when seen
        ),
      );
    }
  }

  /// Clears all plates and resets the state
  /// Called when a draft collection is discarded or saved
  void clearPlates(String newCollectionId) async {
    debugPrint(
      'ManagePlates: clearPlates START - old: $_collectionId, new: $newCollectionId',
    );

    // Increment version to invalidate ALL in-flight requests
    _requestVersion++;
    debugPrint(
      'ManagePlates: clearPlates - version incremented to $_requestVersion',
    );

    // Cancel realtime subscription immediately
    await _realtimeSubscription?.cancel();
    _realtimeSubscription = null;

    // Update collection ID
    _collectionId = newCollectionId;

    // Clear caches
    _plateCache.clear();
    _agentCache.clear();

    // Reset state
    state = const AsyncValue.data(ManagePlatesState());

    debugPrint(
      'ManagePlates: clearPlates COMPLETE - ready for new collection: $newCollectionId',
    );
  }
}
