import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/router/app_routers.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';
import 'package:alsaqr/features/my_files/logic/my_files_notifier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MyFilesScreen extends ConsumerStatefulWidget {
  const MyFilesScreen({super.key});

  @override
  ConsumerState<MyFilesScreen> createState() => _MyFilesScreenState();
}

class _MyFilesScreenState extends ConsumerState<MyFilesScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh the list every time we navigate to this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myFilesProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncFiles = ref.watch(myFilesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalization.myFilesKey.tr()),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: asyncFiles.when(
          data: (files) {
            if (files.isEmpty) {
              return Center(child: Text(AppLocalization.noFilesFoundKey.tr()));
            }
            return ListView.separated(
              itemCount: files.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final file = files[index];
                return _FileTile(file: file);
              },
            );
          },
          error: (error, stack) =>
              Center(child: Text('${'Error'.tr()}: $error')),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  final CollectionModel file;

  const _FileTile({required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        context.push(AppRoutes.collectionDetails, extra: file);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor(context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.insert_drive_file_outlined,
                color: AppColors.primaryColor(context),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.inverseScaffoldBackground(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (file.createdAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _dateText(file.createdAt!, context),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textGrey(context),
                      ),
                    ),
                    Text(
                      _timeText(file.createdAt!, context),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textGrey(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => PopScope(
                    canPop: false,
                    child: AlertDialog(
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(AppLocalization.preparingExportKey.tr()),
                        ],
                      ),
                    ),
                  ),
                );

                try {
                  await ref.read(myFilesProvider.notifier).exportExcel(file.id);
                  if (context.mounted) {
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pop(); // Dismiss loading dialog
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pop(); // Dismiss loading dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${AppLocalization.exportFailedKey.tr()}: $e',
                        ),
                      ),
                    );
                  }
                }
              },
              style: IconButton.styleFrom(
                backgroundColor: isDark ? Colors.grey.shade800 : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                  ),
                ),
              ),
              icon: Icon(
                Icons.share_outlined,
                size: 20,
                color: AppColors.primaryColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateText(DateTime date, BuildContext context) {
    return DateFormat.yMd(context.locale.toString()).format(date);
  }

  String _timeText(DateTime date, BuildContext context) {
    return DateFormat.jm(context.locale.toString()).format(date);
  }
}
