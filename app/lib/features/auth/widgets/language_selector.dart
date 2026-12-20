import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../providers.dart';

/// Myanmar / English segmented switch backed by the settings row.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final l10n = context.l10n;

    return SegmentedButton<String>(
      segments: [
        ButtonSegment(value: 'my', label: Text(l10n.myanmar)),
        ButtonSegment(value: 'en', label: Text(l10n.english)),
      ],
      selected: {language},
      showSelectedIcon: false,
      onSelectionChanged: (selection) {
        final next = selection.first;
        if (next == language) return;
        ref.read(authControllerProvider.notifier).setLanguage(next);
      },
    );
  }
}
