import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/l10n.dart';
import '../../domain/models/billing.dart';

Future<void> openExternalContact(BuildContext context, Uri uri) async {
  final l10n = context.l10n;
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    opened = false;
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.supportLinkFailed)));
  }
}

/// Telegram / phone / chat buttons for reaching the platform admin.
class ContactAdminActions extends ConsumerWidget {
  const ContactAdminActions({
    super.key,
    required this.platform,
    this.showChat = true,
  });

  final PlatformInfo platform;
  final bool showChat;

  bool get _hasAnyContact =>
      platform.adminContactNote.trim().isNotEmpty ||
      platform.hasAdminTelegram ||
      platform.hasAdminPhone ||
      showChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_hasAnyContact) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final telegramUri = platform.adminTelegramUri;
    final phoneUri = platform.adminPhoneUri;
    final buttons = <Widget>[
      if (telegramUri != null)
        OutlinedButton.icon(
          key: const Key('contactAdminTelegram'),
          onPressed: () => openExternalContact(context, telegramUri),
          icon: const Icon(Icons.send_rounded),
          label: Text(l10n.contactAdminTelegram),
        ),
      if (phoneUri != null)
        OutlinedButton.icon(
          key: const Key('contactAdminCall'),
          onPressed: () => openExternalContact(context, phoneUri),
          icon: const Icon(Icons.phone_outlined),
          label: Text(l10n.contactAdminCall),
        ),
      if (showChat)
        FilledButton.tonalIcon(
          key: const Key('contactAdminChat'),
          onPressed: () => context.push('/support'),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: Text(l10n.contactAdminChat),
        ),
    ];
    final note = platform.adminContactNote.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note.isNotEmpty) ...[
          Text(
            note,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (buttons.isNotEmpty)
          Wrap(spacing: 8, runSpacing: 8, children: buttons),
      ],
    );
  }
}
