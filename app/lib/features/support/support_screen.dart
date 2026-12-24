import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../data/remote/api_client.dart';
import '../../domain/models/billing.dart';
import '../../domain/models/support_message.dart';
import '../../providers.dart';
import 'contact_admin_actions.dart';

/// Private support chat between the signed-in owner and the platform admin.
/// Messages refresh every 30 seconds while the screen is open; sending requires
/// a connection, while already loaded messages stay visible when offline.
class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key});

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  List<SupportMessage> _messages = const [];
  PlatformInfo? _platform;
  Timer? _pollTimer;
  bool _loading = true;
  bool _sending = false;
  bool _offline = false;
  String? _error;
  String? _sendError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
    unawaited(_loadPlatform());
    _pollTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _load(quiet: true),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPlatform() async {
    try {
      final platform = await ref.read(syncApiProvider).fetchPlatformInfo();
      if (!mounted) return;
      setState(() => _platform = platform);
    } catch (_) {
      // Contact shortcuts are optional; the chat still works without them.
    }
  }

  Future<void> _load({bool quiet = false}) async {
    final l10n = context.l10n;
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final messages = await ref.read(syncApiProvider).fetchSupportMessages();
      if (!mounted) return;
      final changed =
          messages.length != _messages.length ||
          (messages.isNotEmpty &&
              (_messages.isEmpty || messages.last.id != _messages.last.id));
      setState(() {
        _messages = messages;
        _loading = false;
        _offline = false;
        _error = null;
      });
      if (changed) _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (quiet && _messages.isNotEmpty) {
        setState(() {
          _offline = error.isNetworkError;
          _loading = false;
        });
        return;
      }
      setState(() {
        _loading = false;
        _offline = error.isNetworkError;
        _error = error.isNetworkError
            ? l10n.networkError
            : error.message.isNotEmpty
            ? error.message
            : l10n.supportLoadFailed;
      });
    } catch (_) {
      if (!mounted) return;
      if (quiet && _messages.isNotEmpty) return;
      setState(() {
        _loading = false;
        _error = l10n.supportLoadFailed;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = context.l10n;
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    if (body.length > 1000) {
      setState(() => _sendError = l10n.supportMessageTooLong);
      return;
    }
    setState(() {
      _sending = true;
      _sendError = null;
    });
    try {
      final message = await ref.read(syncApiProvider).sendSupportMessage(body);
      if (!mounted) return;
      setState(() {
        _messages = [..._messages, message];
        _sending = false;
        _offline = false;
      });
      _controller.clear();
      _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendError = error.isNetworkError
            ? l10n.supportSendFailed
            : error.message.isNotEmpty
            ? error.message
            : l10n.supportSendFailed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendError = l10n.supportSendFailed;
      });
    }
  }

  Widget _contactHeader(BuildContext context) {
    final platform = _platform;
    if (platform == null) return const SizedBox.shrink();
    if (platform.adminContactNote.trim().isEmpty &&
        !platform.hasAdminTelegram &&
        !platform.hasAdminPhone) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Card(
      key: const Key('supportContactCard'),
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.contactAdminTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ContactAdminActions(platform: platform, showChat: false),
          ],
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, SupportMessage message) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final isAdmin = message.isAdmin;
    return Align(
      alignment: isAdmin ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        key: Key('supportMessage_${message.id}'),
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isAdmin ? scheme.surfaceContainerHighest : scheme.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isAdmin ? scheme.onSurface : scheme.onPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${isAdmin ? l10n.supportAdmin : l10n.supportYou} · '
              '${formatSyncTimestamp(message.createdAt, locale: Localizations.localeOf(context).languageCode)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isAdmin
                    ? scheme.onSurfaceVariant
                    : scheme.onPrimary.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final hasContactHeader =
        _platform != null &&
        (_platform!.adminContactNote.trim().isNotEmpty ||
            _platform!.hasAdminTelegram ||
            _platform!.hasAdminPhone);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.supportChatTitle),
        actions: [
          IconButton(
            key: const Key('supportRefreshButton'),
            tooltip: l10n.supportRefresh,
            onPressed: _loading ? null : () => _load(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_offline)
              Container(
                key: const Key('supportOfflineBanner'),
                width: double.infinity,
                color: scheme.tertiaryContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  l10n.networkError,
                  style: TextStyle(color: scheme.onTertiaryContainer),
                ),
              ),
            if (hasContactHeader) _contactHeader(context),
            Expanded(
              child: _loading && _messages.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null && _messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            FilledButton.tonal(
                              key: const Key('supportRetryButton'),
                              onPressed: () => _load(),
                              child: Text(l10n.supportRetry),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.supportChatEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      key: const Key('supportMessagesList'),
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      children: [
                        for (final message in _messages)
                          _bubble(context, message),
                      ],
                    ),
            ),
            if (_sendError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _sendError!,
                    key: const Key('supportSendError'),
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('supportMessageField'),
                      controller: _controller,
                      enabled: !_sending,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: l10n.supportMessageHint,
                        counterText: '',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const Key('supportSendButton'),
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(l10n.supportSend),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
