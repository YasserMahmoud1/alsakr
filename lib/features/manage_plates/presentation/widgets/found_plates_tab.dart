import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_providers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class FoundPlatesTab extends ConsumerStatefulWidget {
  final String collectionId;
  const FoundPlatesTab({super.key, required this.collectionId});

  @override
  ConsumerState<FoundPlatesTab> createState() => _FoundPlatesTabState();
}

class _FoundPlatesTabState extends ConsumerState<FoundPlatesTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FoundPlatesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload data if collectionId changed
    if (oldWidget.collectionId != widget.collectionId) {
      ref.read(managePlatesProvider.notifier).loadPlates(widget.collectionId);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = ref.read(managePlatesProvider);
      final data = state.value;
      if (data != null &&
          !data.isLoadingMoreFound &&
          data.foundPlatesCursor != null) {
        ref.read(managePlatesProvider.notifier).loadMoreFound();
      }
    }
  }

  void _showDetailsBottomSheet(dynamic item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Plate Details',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              AppLocalization.plateNumberKey.tr(),
              item.plateNumber,
            ),
            _buildDetailRow(
              AppLocalization.agentKey.tr(),
              item.agentName ?? '-',
            ),
            _buildDetailRow(
              AppLocalization.carTypeKey.tr(),
              item.agentType ?? '-',
            ),
            _buildDetailRow(
              AppLocalization.chassisNumberKey.tr(),
              item.chassisNumber ?? '-',
            ),
            _buildDetailRow('Date', item.matchedAt),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(AppLocalization.cancelKey.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.location_on),
                    label: Text(AppLocalization.locationKey.tr()),
                    onPressed: () async {
                      if (item.locationLat != null &&
                          item.locationLong != null) {
                        final uri = Uri.parse(
                          'https://www.google.com/maps/search/?api=1&query=${item.locationLat},${item.locationLong}',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Could not launch maps'),
                              ),
                            );
                          }
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Location data not available for this record',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text('$label: $value'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final headerColor = isDark ? const Color(0xFF2C2C2C) : Colors.grey.shade100;

    final state = ref.watch(managePlatesProvider);
    final plates = state.value?.foundPlates ?? [];
    final isLoadingMore = state.value?.isLoadingMoreFound ?? false;

    if (state.isLoading && plates.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
      child: Column(
        children: [
          // Header
          Container(
            height: 48,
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
                  AppLocalization.agentKey.tr(),
                  borderColor,
                  flex: 3,
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: plates.isEmpty
                ? Center(
                    child: Text(
                      AppLocalization.noMatchingPlatesFoundKey.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.grey : Colors.grey.shade600,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(0),
                    itemCount: plates.length + (isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == plates.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final item = plates[index];
                      // Date parsing logic removed as column is removed from view,
                      // but 'item.matchedAt' is still available if needed for dialog (kept in dialog code).

                      return GestureDetector(
                        onLongPress: () => _showDetailsBottomSheet(item),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            border: Border(
                              left: BorderSide(color: borderColor),
                              right: BorderSide(color: borderColor),
                              bottom: BorderSide(color: borderColor),
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildCell(
                                item.plateNumber,
                                borderColor,
                                flex: 2,
                              ),
                              Expanded(
                                flex: 3,
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      right: BorderSide(color: borderColor),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item.agentName ?? '-',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (item.agentType != null ||
                                          item.chassisNumber != null)
                                        Text(
                                          '${item.agentType ?? '-'} • ${item.chassisNumber ?? '-'}',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: isDark
                                                ? Colors.grey.shade400
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, Color borderColor, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        child: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildCell(String text, Color borderColor, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
