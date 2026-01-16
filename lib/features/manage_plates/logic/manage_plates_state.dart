import 'package:alsaqr/features/manage_plates/data/models/found_plate_model/found_plate_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/page_cursors/page_cursors.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';

class ManagePlatesState {
  final List<PlateModel> plates;
  final List<FoundPlateModel> foundPlates;

  final PlatesCursor? platesCursor;
  final FoundCursor? foundPlatesCursor;

  // Loading states
  final bool isLoadingInitial;
  final bool isLoadingMorePlates;
  final bool isLoadingMoreFound;
  final String? highlightedFoundPlateId;
  final int unseenFoundCount;

  const ManagePlatesState({
    this.plates = const [],
    this.foundPlates = const [],
    this.platesCursor,
    this.foundPlatesCursor,
    this.isLoadingInitial = false,
    this.isLoadingMorePlates = false,
    this.isLoadingMoreFound = false,
    this.highlightedFoundPlateId,
    this.unseenFoundCount = 0,
  });

  ManagePlatesState copyWith({
    List<PlateModel>? plates,
    List<FoundPlateModel>? foundPlates,
    PlatesCursor? platesCursor,
    FoundCursor? foundPlatesCursor,
    bool? isLoadingInitial,
    bool? isLoadingMorePlates,
    bool? isLoadingMoreFound,
    String? highlightedFoundPlateId,
    int? unseenFoundCount,
  }) {
    return ManagePlatesState(
      plates: plates ?? this.plates,
      foundPlates: foundPlates ?? this.foundPlates,
      platesCursor: platesCursor ?? this.platesCursor,
      foundPlatesCursor: foundPlatesCursor ?? this.foundPlatesCursor,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMorePlates: isLoadingMorePlates ?? this.isLoadingMorePlates,
      isLoadingMoreFound: isLoadingMoreFound ?? this.isLoadingMoreFound,
      highlightedFoundPlateId:
          highlightedFoundPlateId ?? this.highlightedFoundPlateId,
      unseenFoundCount: unseenFoundCount ?? this.unseenFoundCount,
    );
  }
}
