import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Dialog that asks for a custom expense category name and returns the
/// trimmed name when valid, or `null` when dismissed.
class CategoryNameDialog extends StatefulWidget {
  const CategoryNameDialog({
    super.key,
    required this.fieldKey,
    required this.confirmKey,
  });

  final Key fieldKey;
  final Key confirmKey;

  @override
  State<CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<CategoryNameDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = l10n.categoryNameRequired);
      return;
    }
    if (value.length > 60) {
      setState(() => _error = l10n.categoryNameTooLong);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.newCategory),
      content: TextField(
        key: widget.fieldKey,
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        decoration: InputDecoration(
          labelText: l10n.categoryName,
          errorText: _error,
        ),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(l10n),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        FilledButton(
          key: widget.confirmKey,
          onPressed: () => _submit(l10n),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
