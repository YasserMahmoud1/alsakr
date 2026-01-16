import 'dart:async';
import 'dart:ui' as ui;
import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:alsaqr/features/agent_plates/logic/agent_plates_notifier/agent_plates_notifier.dart';
import 'package:alsaqr/features/agent_plates/presentation/widgets/agent_plate_cell.dart';
import 'package:alsaqr/features/agent_plates/presentation/widgets/agent_plate_header_cell.dart';
import 'package:alsaqr/features/agent_plates/presentation/widgets/agent_plates_search_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AgentPlates extends ConsumerStatefulWidget {
  const AgentPlates({super.key});

  @override
  ConsumerState<AgentPlates> createState() => _AgentPlatesState();
}

class _AgentPlatesState extends ConsumerState<AgentPlates> {
  final TextEditingController _searchController = TextEditingController();
  final TransformationController _transformationController =
      TransformationController();
  String _searchQuery = "";
  String _selectedFilter = "all";
  Timer? _debounce;

  final GlobalKey _contentKey = GlobalKey();
  double _viewportHeight = 0;
  bool _hasSetInitialPosition = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    _transformationController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(agentPlatesProvider.notifier).fetchAgents();
      _fetchData();
    });
  }

  void _onScroll() {
    if (_contentKey.currentContext == null) return;

    final matrix = _transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    final translationY = matrix.getTranslation().y;
    final contentHeight = _contentKey.currentContext!.size!.height;

    // Calculate the visible bottom position in the content's coordinate space
    // Since translation is negative when scrolling down:
    // visibleBottom = (-translationY + _viewportHeight) / scale
    final visibleBottom = (-translationY + _viewportHeight) / scale;

    // Trigger load more when we are close to the bottom (e.g., 200 pixels away)
    if (visibleBottom >= contentHeight - 200) {
      final state = ref.read(agentPlatesProvider);
      if (state.hasMore && !state.isLoadingMore && !state.isLoading) {
        _fetchData(isLoadMore: true);
      }
    }
  }

  void _clearAll() {
    setState(() {
      _searchController.clear();
      _searchQuery = "";
      _selectedFilter = "all";
    });
    _fetchData();
  }

  void _fetchData({bool isLoadMore = false}) {
    String? agent;

    if (_selectedFilter == 'checked') {
      // Logic for checked plates if needed
    } else if (_selectedFilter != 'all') {
      agent = _selectedFilter;
    }

    ref
        .read(agentPlatesProvider.notifier)
        .fetchAgentPlates(
          searchQuery: _searchQuery,
          agent: agent,
          isLoadMore: isLoadMore,
        );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query;
      });
      _fetchData();
    });
  }

  void _onFilterTap() {
    if (ref.read(agentPlatesProvider).agents.isEmpty) {
      ref.read(agentPlatesProvider.notifier).fetchAgents();
    }
  }

  void _onFilterChanged(String value) {
    setState(() {
      _selectedFilter = value;
    });
    _fetchData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _transformationController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final headerColor = isDark ? const Color(0xFF2C2C2C) : Colors.grey.shade100;

    final state = ref.watch(agentPlatesProvider);

    return Scaffold(
      body: Column(
        children: [
          // Search Bar & Filter
          AgentPlatesSearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            onClear: _clearAll,
            selectedFilter: _selectedFilter,
            onFilterTap: _onFilterTap,
            onFilterChanged: _onFilterChanged,
            agents: state.agents,
          ),

          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.errorMessage != null
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48.sp,
                            color: Colors.red.shade400,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            AppLocalization.errorLoadingDataKey.tr(),
                            style: AppTextStyles.font14Bold(context),
                            textAlign: TextAlign.center,
                          ),
                          if (kDebugMode) ...[
                            SizedBox(height: 8.h),
                            Text(
                              state.errorMessage!,
                              style: AppTextStyles.font14Regular(
                                context,
                              ).copyWith(color: AppColors.textGrey(context)),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          SizedBox(height: 16.h),
                          ElevatedButton.icon(
                            onPressed: () => ref
                                .read(agentPlatesProvider.notifier)
                                .fetchAgentPlates(),
                            icon: const Icon(Icons.refresh),
                            label: Text(AppLocalization.retryKey.tr()),
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      _viewportHeight = constraints.maxHeight;

                      // Initial scroll to the right side if content is wider than viewport
                      // This ensures we see the Plate Number (Right side) first in RTL-like table
                      if (!_hasSetInitialPosition) {
                        final double minContentWidth = 700.w;
                        final double viewportWidth = constraints.maxWidth;
                        if (minContentWidth > viewportWidth) {
                          // Calculate offset to shift content to the left, revealing the right side
                          final double xOffset =
                              -(minContentWidth - viewportWidth);
                          // Schedule the update safely
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              _transformationController.value =
                                  Matrix4.translationValues(xOffset, 0, 0);
                            }
                          });
                        }
                        _hasSetInitialPosition = true;
                      }

                      return InteractiveViewer(
                        transformationController: _transformationController,
                        constrained: false,
                        scaleEnabled: true,
                        minScale: 0.5,
                        maxScale: 4.0,
                        // alignment: Alignment.topRight,
                        child: Container(
                          key: _contentKey,
                          width: constraints.maxWidth > 700.w
                              ? constraints.maxWidth
                              : 700.w,
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Headers Row
                              Container(
                                decoration: BoxDecoration(
                                  color: headerColor,
                                  border: Border(
                                    top: BorderSide(color: borderColor),
                                    left: BorderSide(color: borderColor),
                                    bottom: BorderSide(color: borderColor),
                                  ),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(8.r),
                                    topRight: Radius.circular(8.r),
                                  ),
                                ),
                                child: Directionality(
                                  textDirection: ui.TextDirection.rtl,
                                  child: Row(
                                    children: [
                                      AgentPlateHeaderCell(
                                        title: AppLocalization.plateNumberKey
                                            .tr(),
                                        borderColor: borderColor,
                                        flex: 2,
                                      ),
                                      AgentPlateHeaderCell(
                                        title: AppLocalization.carTypeKey.tr(),
                                        borderColor: borderColor,
                                        flex: 3,
                                      ),
                                      AgentPlateHeaderCell(
                                        title: AppLocalization.agentKey.tr(),
                                        borderColor: borderColor,
                                        flex: 3,
                                      ),
                                      AgentPlateHeaderCell(
                                        title: AppLocalization.chassisNumberKey
                                            .tr(),
                                        borderColor: borderColor,
                                        flex: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // List of ROWS
                              if (state.plates.isEmpty)
                                Padding(
                                  padding: EdgeInsets.all(32.h),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.inbox_outlined,
                                        size: 48.sp,
                                        color: AppColors.textGrey(context),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        AppLocalization.noPlatesFoundKey.tr(),
                                        style:
                                            AppTextStyles.font14Regular(
                                              context,
                                            ).copyWith(
                                              color: AppColors.textGrey(
                                                context,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: state.plates.length,
                                  itemBuilder: (context, index) {
                                    final plate = state.plates[index];
                                    final isChecked = plate.isChecked;

                                    return GestureDetector(
                                      child: Container(
                                        height: 48.h,
                                        decoration: BoxDecoration(
                                          color: isChecked
                                              ? AppColors.primaryColor(
                                                  context,
                                                ).withValues(alpha: 0.1)
                                              : (isDark
                                                    ? const Color(0xFF1E1E1E)
                                                    : Colors.white),
                                          border: Border(
                                            left: BorderSide(
                                              color: borderColor,
                                            ),
                                            bottom: BorderSide(
                                              color: borderColor,
                                            ),
                                          ),
                                        ),
                                        child: Directionality(
                                          textDirection: ui.TextDirection.rtl,
                                          child: Row(
                                            children: [
                                              AgentPlateCell(
                                                text: plate.plateNumber,
                                                borderColor: borderColor,
                                                flex: 2,
                                                isBold: isChecked,
                                              ),
                                              AgentPlateCell(
                                                text: plate.type,
                                                borderColor: borderColor,
                                                flex: 3,
                                              ),
                                              AgentPlateCell(
                                                text: plate.agent,
                                                borderColor: borderColor,
                                                flex: 3,
                                                textColor:
                                                    AppColors.primaryColor(
                                                      context,
                                                    ),
                                              ),
                                              AgentPlateCell(
                                                text: plate.chassisNumber,
                                                borderColor: borderColor,
                                                flex: 3,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              if (state.isLoadingMore)
                                Padding(
                                  padding: EdgeInsets.all(16.h),
                                  child: const CircularProgressIndicator(),
                                ),
                              SizedBox(height: 16.h), // Bottom padding
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
