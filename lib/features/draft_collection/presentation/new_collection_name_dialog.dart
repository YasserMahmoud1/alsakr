import 'package:alsaqr/features/draft_collection/logic/draft_collection_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:alsaqr/core/localization/app_localization.dart';

class NewCollectionNameDialog extends ConsumerStatefulWidget {
  final String collectionId;
  const NewCollectionNameDialog({super.key, required this.collectionId});

  @override
  ConsumerState<NewCollectionNameDialog> createState() =>
      _NewCollectionNameDialogState();
}

class _NewCollectionNameDialogState
    extends ConsumerState<NewCollectionNameDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalization.enterNameErrorKey.tr())),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref
          .read(draftCollectionProvider.notifier)
          .saveDraft(widget.collectionId, name);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalization.errorSavingKey.tr()}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalization.newCollectionTitleKey.tr()),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: AppLocalization.collectionNameHintKey.tr(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: Text(AppLocalization.cancelKey.tr()),
        ),
        TextButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(AppLocalization.saveKey.tr()),
        ),
      ],
    );
  }
}
