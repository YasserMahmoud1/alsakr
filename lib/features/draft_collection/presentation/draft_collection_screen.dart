import 'package:alsaqr/core/services/auth_service.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/features/draft_collection/logic/draft_collection_notifier.dart';
import 'package:alsaqr/features/draft_collection/presentation/new_collection_name_dialog.dart';
import 'package:alsaqr/features/manage_plates/logic/keyboard_visibility_provider.dart';
import 'package:alsaqr/features/manage_plates/presentation/manage_plates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:alsaqr/core/localization/app_localization.dart';

class RecordPlateScreen extends ConsumerWidget {
  const RecordPlateScreen({super.key});

  Future<void> _handleDiscard(BuildContext context, WidgetRef ref) async {
    final collectionId = ref.read(authServiceProvider).draftCollectionId;
    if (collectionId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalization.discardDraftTitleKey.tr()),
        content: Text(AppLocalization.discardDraftMessageKey.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalization.cancelKey.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalization.discardKey.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // Hide the keyboard panel before discarding
      ref.read(keyboardVisibilityProvider.notifier).hide();

      await ref
          .read(draftCollectionProvider.notifier)
          .discardDraft(collectionId);

      // The authService should have created a new draft collection
      // The widget will rebuild automatically via ref.watch(authServiceProvider)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalization.draftDiscardedKey.tr())),
        );
      }
    }
  }

  Future<void> _handleSave(BuildContext context, WidgetRef ref) async {
    final collectionId = ref.read(authServiceProvider).draftCollectionId;
    if (collectionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalization.noActiveDraftKey.tr())),
      );
      return;
    }

    final success = await showDialog<bool>(
      context: context,
      builder: (context) => NewCollectionNameDialog(collectionId: collectionId),
    );

    if (success == true && context.mounted) {
      // Hide the keyboard panel after saving
      ref.read(keyboardVisibilityProvider.notifier).hide();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalization.collectionSavedKey.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionId = ref.watch(authServiceProvider).draftCollectionId;
    ref.listen(draftCollectionProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${next.error}')));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalization.recordPlateKey.tr()),
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () => _handleDiscard(context, ref),
          icon: Icon(Icons.close, color: AppColors.primaryColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => _handleSave(context, ref),
            child: Text(
              AppLocalization.saveKey.tr(),
              style: TextStyle(
                color: AppColors.primaryColor(context),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
        centerTitle: true,
      ),
      body: collectionId != null
          ? ManagePlates(
              key: ValueKey(collectionId),
              collectionId: collectionId,
            )
          : Center(child: Text(AppLocalization.noDraftCollectionFoundKey.tr())),
    );
  }
}
