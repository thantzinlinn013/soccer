import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Soft-delete confirmation. Returns `true` when the user confirms.
Future<bool> confirmExpenseDelete(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;

      return AlertDialog(
        title: Text(context.l10n.deleteExpenseQuestion),
        content: Text(context.l10n.deleteExpenseHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.discard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: Text(context.l10n.deleteExpense),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
