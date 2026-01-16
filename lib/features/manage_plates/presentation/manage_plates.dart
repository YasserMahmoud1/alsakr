import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/features/manage_plates/presentation/widgets/add_plates_tab.dart';
import 'package:alsaqr/features/manage_plates/presentation/widgets/found_plates_tab.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:alsaqr/core/localization/app_localization.dart';

class ManagePlates extends ConsumerStatefulWidget {
  final String collectionId;

  const ManagePlates({super.key, required this.collectionId});

  @override
  ConsumerState<ManagePlates> createState() => _ManagePlatesState();
}

class _ManagePlatesState extends ConsumerState<ManagePlates>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      // Tab changed
      if (_tabController.index == 1) {
        // Switched to Found Plates
        ref.read(managePlatesProvider.notifier).markFoundAsSeen();
      }
    } else if (!_tabController.indexIsChanging && _tabController.index == 1) {
      // Also handle case where it settles on 1 (sometimes indexIsChanging is misleading on swipe)
      // But listener fires multiple times. Just calling it is safe as it checks count > 0 internally.
      ref.read(managePlatesProvider.notifier).markFoundAsSeen();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(managePlatesProvider);
    final unseenCount = state.value?.unseenFoundCount ?? 0;

    return Column(
      children: [
        Container(
          color: AppColors.bottomNavBarBackgroundDark,
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primaryColor(context),
            unselectedLabelColor: AppColors.textGrey(context),
            indicatorColor: AppColors.primaryColor(context),
            tabs: [
              Tab(text: AppLocalization.addPlatesKey.tr()),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppLocalization.foundPlatesKey.tr()),
                    if (unseenCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unseenCount > 99 ? '99+' : '$unseenCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              AddPlatesTab(
                key: ValueKey('add_${widget.collectionId}'),
                collectionId: widget.collectionId,
              ),
              FoundPlatesTab(
                key: ValueKey('found_${widget.collectionId}'),
                collectionId: widget.collectionId,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
