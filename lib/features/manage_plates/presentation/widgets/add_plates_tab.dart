import 'dart:ui' as ui;
import 'dart:async';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/features/manage_plates/data/models/found_plate_model/found_plate_model.dart';
import 'package:alsaqr/features/manage_plates/presentation/plate_editor_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_providers.dart';
import 'package:alsaqr/features/manage_plates/logic/keyboard_visibility_provider.dart';
import 'package:geolocator/geolocator.dart';

class PlateRowData {
  String id;
  String plateNumber;
  String type;
  String location;
  String? agent;
  String? chassis;
  bool isChecked;
  dynamic originalItem;
  bool isOptimistic;

  PlateRowData({
    required this.id,
    this.plateNumber = '',
    this.type = '',
    this.location = '',
    this.agent,
    this.chassis,
    this.isChecked = false,
    this.originalItem,
    this.isOptimistic = false,
  });
}

class AddPlatesTab extends ConsumerStatefulWidget {
  final String collectionId;

  const AddPlatesTab({super.key, required this.collectionId});

  @override
  ConsumerState<AddPlatesTab> createState() => _AddPlatesTabState();
}

class _AddPlatesTabState extends ConsumerState<AddPlatesTab> {
  final TransformationController _transformationController =
      TransformationController();
  final GlobalKey _contentKey = GlobalKey();

  int? _editingRowIndex;
  int? _editingColIndex; // 0=Plate, 1=Type
  bool _isKeyboardVisible = false;
  String _pendingPlateNumber = '';
  // For "Add" row
  bool _isAddingNew = false;

  double _viewportHeight = 0;

  // Hot stream location tracking
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStreamSubscription;

  // Type editing controller and focus node
  TextEditingController? _typeController;
  FocusNode? _typeFocusNode;

  // Track dismissal of notification to prevent loop or immediate dismissal
  String? _dismissingHighlightId;

  @override
  void initState() {
    super.initState();
    debugPrint(
      'AddPlatesTab: initState - collectionId: ${widget.collectionId}',
    );
    _transformationController.addListener(_onScroll);

    // Load plates when first mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
        'AddPlatesTab: calling loadPlates - collectionId: ${widget.collectionId}',
      );
      ref.read(managePlatesProvider.notifier).loadPlates(widget.collectionId);
    });

    // Start location stream (Hot Stream approach)
    _startLocationStream();

    // Listen to keyboard visibility provider to allow external control
    ref.listenManual(keyboardVisibilityProvider, (previous, next) {
      if (!next && _isKeyboardVisible) {
        setState(() {
          _isKeyboardVisible = false;
          _editingRowIndex = null;
          _isAddingNew = false;
        });
      }
    });
  }

  /// Starts listening to location updates in the background
  /// This "warms up" the GPS so location is ready when user saves
  void _startLocationStream() async {
    try {
      // Check permissions first
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Can't get location, will use 0,0 as fallback
        return;
      }

      // Get initial position immediately
      try {
        _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 5),
        );
      } catch (e) {
        // If initial fetch fails, stream will update it
      }

      // Subscribe to position stream for continuous updates
      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      );

      _positionStreamSubscription =
          Geolocator.getPositionStream(
            locationSettings: locationSettings,
          ).listen(
            (Position position) {
              _currentPosition = position;
            },
            onError: (error) {
              // Silently handle errors, keep last known position
            },
          );
    } catch (e) {
      // If location setup fails, continue without location
      // Will use 0,0 as fallback when saving
    }
  }

  @override
  void didUpdateWidget(AddPlatesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint(
      'AddPlatesTab: didUpdateWidget - old: ${oldWidget.collectionId}, new: ${widget.collectionId}',
    );
    // Reload data if collectionId changed
    if (oldWidget.collectionId != widget.collectionId) {
      debugPrint(
        'AddPlatesTab: collection ID changed, calling loadPlates - collectionId: ${widget.collectionId}',
      );
      ref.read(managePlatesProvider.notifier).loadPlates(widget.collectionId);
    }
  }

  void _centerAddRow() {
    if (_viewportHeight <= 0) return;

    final plates = ref.read(managePlatesProvider).value?.plates ?? [];
    final int plateCount = plates.length;

    // Constants matching UI
    const double rowHeight = 48.0;
    const double headerHeight = 48.0; // Padding 12*2 + Text ~20-24 = ~48

    // Current scale
    final double scale = _transformationController.value.getMaxScaleOnAxis();

    // Calculate World Position of Add Row Center
    final double addRowTop = headerHeight + (plateCount * rowHeight);
    final double addRowCenter = addRowTop + (rowHeight / 2);

    // Calculate Required Translation Y
    // ViewportCenter = (RowCenter * Scale) + TranslationY
    // TranslationY = ViewportCenter - (RowCenter * Scale)
    double targetDy = (_viewportHeight / 2) - (addRowCenter * scale);

    // Constraint: Don't scroll (pull down) if row is already above center (short list),
    // unless forcing center?
    // "3- when ... add button below the center ... scroll up".
    // This implies we clamp to max 0 (top of content at top of viewport).
    if (targetDy > 0) targetDy = 0;

    // Apply
    final newMatrix = _transformationController.value.clone();
    newMatrix[13] = targetDy; // Set Y translation directly

    // Animate? TransformationController doesn't support animation natively easily without controller.
    // Just set for now to meet functional requirement.
    _transformationController.value = newMatrix;
  }

  void _onScroll() {
    // Reverse pagination: Load older items when scrolling up (near top)
    final matrix = _transformationController.value;
    final double yTranslation = matrix.getTranslation().y;

    // Best effort trigger:
    // If `yTranslation` is close to 0 (top edge of content is visible), attempt load more.
    if (yTranslation >= -50) {
      final state = ref.read(managePlatesProvider);
      final data = state.value;
      if (data != null &&
          !data.isLoadingMorePlates &&
          data.platesCursor != null) {
        ref.read(managePlatesProvider.notifier).loadMorePlates();
      }
    }
  }

  /// Scrolls to show the last plate in the list
  /// Leaves space for 3 more plates below for better visibility
  void _scrollToLastPlate() {
    if (_viewportHeight <= 0) return;

    final plates = ref.read(managePlatesProvider).value?.plates ?? [];
    if (plates.isEmpty) return;

    // Constants matching UI
    const double rowHeight = 48.0;
    const int spaceBelowInRows = 3; // Space for 3 more plates below

    // Current scale
    final double scale = _transformationController.value.getMaxScaleOnAxis();

    // Calculate position of the last plate
    // Note: Header is now sticky, so we don't include headerHeight
    // Last plate is at index (plates.length - 1)
    final double lastPlateTop = (plates.length - 1) * rowHeight;
    final double lastPlateBottom = lastPlateTop + rowHeight;

    // Add extra space below for 3 more plates
    final double extraSpace = spaceBelowInRows * rowHeight;
    final double targetBottom = lastPlateBottom + extraSpace;

    // We want the last plate visible with space below
    // Calculate the Y translation needed
    double targetDy = _viewportHeight - (targetBottom * scale);

    // Don't scroll past the top (content shouldn't go below viewport top)
    if (targetDy > 0) targetDy = 0;

    // Apply the transformation
    final newMatrix = _transformationController.value.clone();
    newMatrix[13] = targetDy; // Set Y translation

    _transformationController.value = newMatrix;
  }

  void _startEditing(int rowIndex, int colIndex) {
    if (colIndex != 0 && colIndex != 1) return;

    final plates = ref.read(managePlatesProvider).value?.plates ?? [];

    // If we double tap an existing row while "Add Mode" was active, cancel add mode.
    if (rowIndex < plates.length && _isAddingNew) {
      _isAddingNew = false;
    }

    setState(() {
      _editingRowIndex = rowIndex;
      _editingColIndex = colIndex;
    });

    // If adding new, we always start empty as per user request "show new empty row" and don't show previous pending?
    // User: "I want to clear the panel to be ready to add the plate after... and I don't want to plate I enter to be visable"
    // So if I tap on adding row again? It should probably be empty or current pending?
    // "when I press add ... I want to show new empty row ... selected".
    // This implies starting fresh.

    final plateVal = (_isAddingNew && rowIndex == plates.length)
        ? '' // Always start empty for add? Or keep pending if re-tapping? User said "clear panel... ready to add after". logic handles that.
        : (rowIndex < plates.length ? plates[rowIndex].plateNumber : '');

    if (colIndex == 0) {
      setState(() {
        _isKeyboardVisible = true;
        _pendingPlateNumber = plateVal;
      });
      // Sync with provider
      ref.read(keyboardVisibilityProvider.notifier).show();
    } else if (colIndex == 1) {
      // Type editing - setup controller and focus node
      final typeVal = rowIndex < plates.length ? plates[rowIndex].type : '';

      // Dispose previous if exists
      _typeController?.dispose();
      _typeFocusNode?.dispose();

      _typeController = TextEditingController(text: typeVal);
      _typeFocusNode = FocusNode();

      // Listen for focus changes to detect keyboard dismissal
      _typeFocusNode!.addListener(() {
        if (!_typeFocusNode!.hasFocus) {
          // Keyboard was dismissed, save the type
          _handleTypeSubmit(_typeController!.text);
        }
      });

      setState(() {
        _isKeyboardVisible = false;
      });
      // Sync with provider
      ref.read(keyboardVisibilityProvider.notifier).hide();
    }
  }

  void _onAddNewClick() {
    final plates = ref.read(managePlatesProvider).value?.plates ?? [];
    final length = plates.length;
    setState(() {
      _isAddingNew = true;
      _pendingPlateNumber = ''; // Explicitly start fresh
      _startEditing(length, 0);
    });
    // Center it
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerAddRow());
  }

  void _handlePlateSave(String newValue) {
    setState(() {
      _pendingPlateNumber = newValue;
    });

    // Auto-submit for ADD mode when 7 chars are reached
    if (_isAddingNew && newValue.length == 7) {
      _handlePlateSubmit();
    }
  }

  Future<void> _handlePlateSubmit() async {
    if (_pendingPlateNumber.isEmpty) return;

    if (_isAddingNew) {
      // Must have 7 chars to adding automatically
      if (_pendingPlateNumber.length < 7) return;

      // Store the plate number before clearing
      final plateToAdd = _pendingPlateNumber;

      // IMMEDIATELY clear input and hide keyboard for instant feedback
      setState(() {
        _pendingPlateNumber = '';
        _isKeyboardVisible = true; // Keep keyboard visible for next entry
        _isAddingNew = true;
      });

      // Get location from hot stream (instant, no waiting!)
      double lat = _currentPosition?.latitude ?? 0;
      double long = _currentPosition?.longitude ?? 0;

      // Call addPlate - this will show the optimistic (disabled) row
      await ref
          .read(managePlatesProvider.notifier)
          .addPlate(plateNumber: plateToAdd, longitude: long, latitude: lat);

      // Update editing index to point to the new end of list
      setState(() {
        final newLen = ref.read(managePlatesProvider).value?.plates.length ?? 0;
        _editingRowIndex = newLen;
      });

      // Auto-scroll to show the newly added plate
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToLastPlate();
      });
    } else {
      // Update existing plate
      if (_editingRowIndex != null) {
        final plates = ref.read(managePlatesProvider).value?.plates ?? [];
        if (_editingRowIndex! < plates.length) {
          final plate = plates[_editingRowIndex!];
          if (plate.plateNumber != _pendingPlateNumber) {
            // IMMEDIATELY hide keyboard before update
            setState(() {
              _isKeyboardVisible = false;
              _editingRowIndex = null;
            });

            // Get location from hot stream (instant, no waiting!)
            double lat = _currentPosition?.latitude ?? 0;
            double long = _currentPosition?.longitude ?? 0;

            // Call updatePlateNumber - this will show the optimistic (disabled) state
            await ref
                .read(managePlatesProvider.notifier)
                .updatePlateNumber(plate.id, _pendingPlateNumber, lat, long);
          } else {
            // No change, just close keyboard
            setState(() {
              _isKeyboardVisible = false;
              _editingRowIndex = null;
            });
          }
        }
      }
    }
  }

  Future<void> _handleDeletePlate(String plateId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalization.deleteKey.tr()),
        content: const Text('Are you sure you want to delete this plate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalization.cancelKey.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalization.deleteKey.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      ref.read(managePlatesProvider.notifier).deletePlate(plateId);
    }
  }

  void _handleTypeSubmit(String val) {
    if (_editingRowIndex != null) {
      final plates = ref.read(managePlatesProvider).value?.plates ?? [];
      if (_editingRowIndex! < plates.length) {
        final plate = plates[_editingRowIndex!];
        if (plate.type != val) {
          ref
              .read(managePlatesProvider.notifier)
              .updatePlateType(plate.id, val);
        }
      }
    }
    setState(() {
      _editingRowIndex = null;
      _editingColIndex = null;
    });
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _positionStreamSubscription?.cancel();
    _typeController?.dispose();
    _typeFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final headerColor = isDark ? const Color(0xFF2C2C2C) : Colors.grey.shade100;

    ref.listen(managePlatesProvider, (previous, next) {
      // If we went from no plates to some plates, assume initial load and center add row
      if ((previous?.value?.plates.isEmpty ?? true) &&
          (next.value?.plates.isNotEmpty ?? false)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _centerAddRow());
      }
    });

    // Listen to keyboard visibility provider to allow external control
    ref.listen(keyboardVisibilityProvider, (previous, next) {
      if (!next && _isKeyboardVisible) {
        setState(() {
          _isKeyboardVisible = false;
          _editingRowIndex = null;
          _isAddingNew = false;
        });
      }
    });

    final managePlatesState = ref.watch(managePlatesProvider);
    final plates =
        managePlatesState.value?.plates
            .map(
              (plate) => PlateRowData(
                id: plate.id,
                plateNumber: plate.plateNumber,
                type: plate.type ?? '',
                location:
                    'https://www.google.com/maps/search/?api=1&query=${plate.locationLat},${plate.locationLong}',
                originalItem: plate,
                isOptimistic: plate.isOptimistic,
              ),
            )
            .toList() ??
        [];

    final highlightedId = managePlatesState.value?.highlightedFoundPlateId;
    final foundPlates = managePlatesState.value?.foundPlates ?? [];

    // Check if we need to show notification row (highlighted item not in list)
    // Find the details in foundPlates
    final highlightedFoundPlate = highlightedId != null
        ? foundPlates.firstWhere(
            (f) => f.plateId == highlightedId,
            orElse: () => FoundPlateModel(
              id: '',
              plateId: '',
              collectionId: '',
              plateNumber: '',
              matchedAt: '',
            ),
          )
        : null;

    // Use checks: ID valid, not empty, and NOT in current plates list
    final bool showNotification =
        highlightedId != null &&
        highlightedFoundPlate != null &&
        highlightedFoundPlate.plateNumber.isNotEmpty &&
        !_isAddingNew;

    final int itemCount = plates.length + 1 + (showNotification ? 1 : 0);

    return PopScope(
      canPop: !_isKeyboardVisible,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() {
          _isKeyboardVisible = false;
          _editingRowIndex = null;
          _isAddingNew = false;
        });
        // Sync with provider
        ref.read(keyboardVisibilityProvider.notifier).hide();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Capture height roughly
                  if (_viewportHeight != constraints.maxHeight) {
                    _viewportHeight = constraints.maxHeight;
                  }

                  return Column(
                    children: [
                      // Sticky Header (outside InteractiveViewer)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: headerColor,
                            border: Border.all(color: borderColor),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildHeaderCell(
                                AppLocalization.plateNumberKey.tr(),
                                borderColor,
                                flex: 2,
                              ),
                              _buildHeaderCell(
                                AppLocalization.carTypeKey.tr(),
                                borderColor,
                                flex: 3,
                              ),
                              _buildHeaderCell(
                                AppLocalization.locationKey.tr(),
                                borderColor,
                                flex: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Scrollable content (inside InteractiveViewer)
                      Expanded(
                        child: InteractiveViewer(
                          transformationController: _transformationController,
                          constrained: false,
                          scaleEnabled: true,
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Container(
                            key: _contentKey,
                            width: constraints.maxWidth > 700
                                ? constraints.maxWidth
                                : MediaQuery.of(context).size.width,
                            constraints: BoxConstraints(
                              minHeight:
                                  constraints.maxHeight -
                                  48, // Subtract header height
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Rows only (header is now sticky above)
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: itemCount,
                                  itemBuilder: (context, index) {
                                    // 1. Normal Plates
                                    if (index < plates.length) {
                                      final plate = plates[index];
                                      return _buildRow(
                                        index,
                                        borderColor,
                                        isDark,
                                        plates,
                                        foundPlates,
                                        isHighlighted:
                                            plate.id == highlightedId,
                                      );
                                    }

                                    // 2. Add Row
                                    if (index == plates.length) {
                                      if (_isAddingNew) {
                                        return _buildEditingRow(
                                          index,
                                          borderColor,
                                          isDark,
                                          plates,
                                          foundPlates,
                                        );
                                      } else {
                                        return _buildAddRowCell(
                                          borderColor,
                                          isDark,
                                        );
                                      }
                                    }

                                    // 3. Notification Row (index > plates.length)
                                    if (showNotification &&
                                        index == plates.length + 1) {
                                      // Schedule dismissal when this row is rendered (visible)
                                      if (_dismissingHighlightId !=
                                          highlightedId) {
                                        // Mark as being dismissed to prevent duplicate timers
                                        // We do this in a post-frame callback to avoid state modification during build
                                        // but we need to track it locally to avoid scheduling multiple times
                                        // Since we can't modify state here, we rely on the closure capturing the ID
                                        // and checking against a member variable that we update safely?
                                        // Actually, simpler: define the check inside the post frame callback logic?
                                        // No, that triggers every frame.
                                        // We update the member variable immediately? No, 'setState' error.
                                        // We can update a non-final member variable without setState if it doesn't affect build immediately.
                                        _dismissingHighlightId = highlightedId;

                                        WidgetsBinding.instance.addPostFrameCallback((
                                          _,
                                        ) {
                                          Future.delayed(
                                            const Duration(seconds: 4),
                                            () {
                                              if (mounted) {
                                                // Verify it's still the same ID to avoid race conditions
                                                final currentId = ref
                                                    .read(managePlatesProvider)
                                                    .value
                                                    ?.highlightedFoundPlateId;
                                                if (currentId ==
                                                    highlightedId) {
                                                  ref
                                                      .read(
                                                        managePlatesProvider
                                                            .notifier,
                                                      )
                                                      .markFoundAsSeen();
                                                }
                                              }
                                            },
                                          );
                                        });
                                      }

                                      return _buildNotificationRow(
                                        highlightedFoundPlate,
                                        borderColor,
                                        isDark,
                                      );
                                    }

                                    return const SizedBox.shrink();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // Custom Keyboard Panel
            if (_isKeyboardVisible)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.4,
                child: PlateEditorPanel(
                  key: ValueKey(
                    _editingRowIndex != null
                        ? 'edit_$_editingRowIndex'
                        : 'create',
                  ),
                  initialValue: _pendingPlateNumber,
                  onSave: _handlePlateSave,
                  onSubmit: _handlePlateSubmit,
                  actionLabel: _isAddingNew
                      ? AppLocalization.addKey.tr()
                      : AppLocalization.saveKey.tr(),
                  showActionButton: !_isAddingNew,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    int index,
    Color borderColor,
    bool isDark,
    List<PlateRowData> plates,
    List<FoundPlateModel> foundPlates, {
    bool isHighlighted = false,
  }) {
    if (_editingRowIndex == index) {
      return _buildEditingRow(index, borderColor, isDark, plates, foundPlates);
    }

    final row = plates[index];

    return Opacity(
      opacity: row.isOptimistic ? 0.5 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.primaryColor(context).withOpacity(0.2)
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          border: Border(
            left: BorderSide(color: borderColor),
            bottom: BorderSide(color: borderColor),
          ),
        ),
        child: InkWell(
          onLongPress: row.isOptimistic
              ? null
              : () => _handleDeletePlate(row.id),
          child: Row(
            children: [
              _buildCell(
                index,
                0,
                row.plateNumber,
                borderColor,
                flex: 2,
                isEditable: !row.isOptimistic,
              ),
              _buildCell(
                index,
                1,
                row.type,
                borderColor,
                flex: 3,
                isEditable: !row.isOptimistic,
              ),
              _buildLocationCell(row.location, borderColor, 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditingRow(
    int index,
    Color borderColor,
    bool isDark,
    List<PlateRowData> plates,
    List<FoundPlateModel> foundPlates,
  ) {
    // If adding (index == length), user wants empty row selected.
    // If editing (index < length), user wants original value shown, ignoring pending input.
    final plateVal = index == plates.length ? '' : plates[index].plateNumber;
    final typeVal = index == plates.length ? '' : plates[index].type;

    // Use pure calculation for display
    final editor = Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          left: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          _buildEditingCell(index, 0, plateVal, borderColor, flex: 2),
          _buildEditingCell(index, 1, typeVal, borderColor, flex: 3),
          _buildLocationCell(null, borderColor, 1),
        ],
      ),
    );

    // Check against LIVE input
    // Use _pendingPlateNumber if:
    // 1. We are adding a new row (value persists even if editing Type column)
    // 2. We are editing the Plate Number column of an existing row
    final currentValue =
        ((_isAddingNew && index == plates.length) ||
            (_editingRowIndex == index && _editingColIndex == 0))
        ? _pendingPlateNumber
        : plateVal;

    // Check for "Found" match for the PENDING/EDITING value
    final foundInfo = foundPlates.firstWhere(
      (f) => f.plateNumber == currentValue,
      orElse: () => FoundPlateModel(
        id: '',
        plateId: '',
        collectionId: '',
        plateNumber: '',
        matchedAt: '',
      ),
    );

    final bool hasFoundInfo = foundInfo.plateNumber.isNotEmpty;

    if (hasFoundInfo) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          editor,
          _buildNotificationRow(foundInfo, borderColor, isDark),
        ],
      );
    }

    return editor;
  }

  Widget _buildHeaderCell(String title, Color borderColor, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildCell(
    int rowIndex,
    int colIndex,
    String value,
    Color borderColor, {
    int flex = 1,
    bool isEditable = false,
  }) {
    // Both Plate Number (col 0) and Type (col 1) cells should display as text only
    // and become editable only on double-tap
    return Expanded(
      flex: flex,
      child: GestureDetector(
        onDoubleTap: isEditable
            ? () => _startEditing(rowIndex, colIndex)
            : null,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: borderColor)),
          ),
          alignment: Alignment.center,
          child: Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditingCell(
    int rowIndex,
    int colIndex,
    String value,
    Color borderColor, {
    int flex = 1,
  }) {
    final isFocused =
        _editingRowIndex == rowIndex && _editingColIndex == colIndex;

    return Expanded(
      flex: flex,
      child: GestureDetector(
        onDoubleTap: () => _startEditing(rowIndex, colIndex),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: borderColor)),
          ),
          alignment: Alignment.center,
          child: colIndex == 0
              ? Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              : (isFocused
                    ? TextFormField(
                        controller: _typeController,
                        focusNode: _typeFocusNode,
                        textAlign: TextAlign.center,
                        onFieldSubmitted: (val) {
                          _handleTypeSubmit(val);
                        },
                        autofocus: true,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    : Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )),
        ),
      ),
    );
  }

  Widget _buildLocationCell(String? locationUrl, Color borderColor, int flex) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        alignment: Alignment.center,
        child: locationUrl != null
            ? IconButton(
                icon: const Icon(Icons.location_on, color: Colors.blue),
                onPressed: () => launchUrl(Uri.parse(locationUrl)),
                tooltip: 'Open Location',
              )
            : null,
      ),
    );
  }

  Widget _buildNotificationRow(
    FoundPlateModel foundPlate,
    Color borderColor,
    bool isDark,
  ) {
    // 1st cell: Plate Number (Flex 2)
    // 2nd cell: Agent info (Flex 4 - combined flex of Type=3 and Location=1)

    // We want content to be bottom aligned or similar?
    // The requirement says "first cell to be as the size of the plate number cell and the else should be agent data name and chassis number"

    // Also it should "show below every thing".
    // We wrap it in a Container similar to other rows but with highlighting

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryColor(context).withOpacity(0.2),
        // Match border styling of other rows for consistency, or special border?
        // Let's use standard border but maybe highlighted color?
        border: Border(
          left: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          // Cell 1: Plate Number
          Expanded(
            flex: 2,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: borderColor)),
              ),
              alignment: Alignment.center,
              child: Text(
                foundPlate.plateNumber,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Cell 2: Agent Data (Flex 4 = 3+1)
          Expanded(
            flex: 4,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              // No right border needed for last cell generally, but if we want to match previous structure..
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: borderColor),
                ), // Optional
              ),
              child: Text(
                "${foundPlate.agentName ?? 'Unknown'} • ${foundPlate.chassisNumber ?? '-'}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRowCell(Color borderColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          left: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _onAddNewClick,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border(right: BorderSide(color: borderColor)),
                ),
                child: Center(
                  child: Icon(
                    Icons.add,
                    color: AppColors.primaryColor(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
