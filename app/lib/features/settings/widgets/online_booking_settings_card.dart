import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/qr_image.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/validators/myanmar_phone.dart';
import '../../../providers.dart';

/// Online booking switch, custom price and static MMQR payment details.
///
/// Values are stored locally immediately and queued for `PATCH /settings`
/// through the sync outbox, so saving also works offline.
class OnlineBookingSettingsCard extends ConsumerStatefulWidget {
  const OnlineBookingSettingsCard({
    super.key,
    required this.settings,
    required this.readOnly,
  });

  final AppSettings settings;
  final bool readOnly;

  @override
  ConsumerState<OnlineBookingSettingsCard> createState() =>
      _OnlineBookingSettingsCardState();
}

class _OnlineBookingSettingsCardState
    extends ConsumerState<OnlineBookingSettingsCard> {
  final _priceController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _accountPhoneController = TextEditingController();
  final _instructionsController = TextEditingController();

  bool _enabled = false;
  String? _qrImage;
  bool _saving = false;
  bool _picking = false;
  bool _dirty = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(widget.settings);
  }

  @override
  void didUpdateWidget(covariant OnlineBookingSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirty && oldWidget.settings != widget.settings) {
      _load(widget.settings);
    }
  }

  void _load(AppSettings settings) {
    _enabled = settings.onlineBookingEnabled;
    _qrImage = settings.paymentQrImage;
    _priceController.text = settings.onlineBookingPrice?.toString() ?? '';
    _accountNameController.text = settings.paymentAccountName ?? '';
    _accountPhoneController.text = settings.paymentAccountPhone ?? '';
    _instructionsController.text = settings.paymentInstructions ?? '';
  }

  @override
  void dispose() {
    _priceController.dispose();
    _accountNameController.dispose();
    _accountPhoneController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  int get _effectivePrice {
    final parsed = int.tryParse(_priceController.text.trim());
    return parsed ?? AppSettings.defaultOnlineBookingPrice;
  }

  void _markDirty() {
    if (!_dirty) _dirty = true;
  }

  void _toast(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage() async {
    if (_picking || widget.readOnly) return;
    final l10n = context.l10n;
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final bytes = await ref.read(qrImagePickerProvider).pick();
      if (bytes == null) return;
      if (!isSupportedImageBytes(bytes)) {
        if (mounted) setState(() => _error = l10n.qrImageUnsupported);
        return;
      }
      final encoded = encodeQrImageDataUrl(bytes);
      if (encoded == null) {
        if (mounted) setState(() => _error = l10n.qrImageTooLarge);
        return;
      }
      if (!mounted) return;
      setState(() {
        _qrImage = encoded;
        _markDirty();
      });
    } catch (_) {
      if (mounted) setState(() => _error = l10n.qrImageUnsupported);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (_saving || widget.readOnly) return;
    final l10n = context.l10n;

    final priceText = _priceController.text.trim();
    int? price;
    if (priceText.isNotEmpty) {
      price = int.tryParse(priceText);
      if (price == null || price < 1 || price > 100000000) {
        setState(() => _error = l10n.onlineBookingPriceInvalid);
        return;
      }
    }

    final qr = _qrImage?.trim();
    final hasQr = qr != null && qr.isNotEmpty;
    final accountName = _accountNameController.text.trim();
    final accountPhone = _accountPhoneController.text.trim();
    if (_enabled && !hasQr && accountName.isEmpty && accountPhone.isEmpty) {
      setState(() => _error = l10n.paymentDetailsRequired);
      return;
    }
    if (accountPhone.isNotEmpty && !isValidMyanmarPhone(accountPhone)) {
      setState(() => _error = l10n.phoneFormat);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .saveOnlineBookingSettings(
            enabled: _enabled,
            price: price,
            accountName: accountName,
            accountPhone: accountPhone,
            qrImage: hasQr ? qr : null,
            instructions: _instructionsController.text.trim(),
          );
      _dirty = false;
      _toast(l10n.onlineBookingSaved);
      unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    } catch (_) {
      if (mounted) setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _imagePreview(String value) {
    final scheme = Theme.of(context).colorScheme;
    Widget fallback() => Container(
      height: 180,
      alignment: Alignment.center,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.qr_code_2, size: 64, color: scheme.onSurfaceVariant),
    );

    if (value.startsWith('data:image/')) {
      final comma = value.indexOf(',');
      if (comma > 0) {
        try {
          final bytes = base64Decode(value.substring(comma + 1));
          return Image.memory(
            bytes,
            height: 180,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => fallback(),
          );
        } catch (_) {
          return fallback();
        }
      }
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return Image.network(
        value,
        height: 180,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return fallback();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final readOnly = widget.readOnly;
    final qr = _qrImage;
    final hasQr = qr != null && qr.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          key: const Key('onlineBookingEnabledSwitch'),
          contentPadding: EdgeInsets.zero,
          value: _enabled,
          onChanged: readOnly
              ? null
              : (value) => setState(() {
                  _enabled = value;
                  _markDirty();
                }),
          title: Text(l10n.acceptOnlineBookings),
          subtitle: Text(
            _enabled ? l10n.onlineBookingOn : l10n.onlineBookingOff,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: Text(
            l10n.acceptOnlineBookingsHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        TextField(
          key: const Key('onlineBookingPriceField'),
          controller: _priceController,
          enabled: !readOnly,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) {
            _markDirty();
            setState(() {});
          },
          decoration: InputDecoration(
            labelText: l10n.onlineBookingPrice,
            helperText: l10n.onlineBookingPriceHint,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.sell_outlined),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.effectiveOnlineBookingPrice(formatMmk(_effectivePrice)),
          key: const Key('effectiveOnlinePrice'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.mmqrImage,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton.tonalIcon(
              key: const Key('pickQrImageButton'),
              onPressed: readOnly || _saving || _picking
                  ? null
                  : _pickImage,
              icon: _picking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.qr_code_2),
              label: Text(hasQr ? l10n.changeQrImage : l10n.pickQrImage),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.mmqrImageHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (hasQr) ...[
          const SizedBox(height: 10),
          Container(
            key: const Key('qrImagePreview'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: _imagePreview(qr),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('removeQrImageButton'),
              onPressed: readOnly
                  ? null
                  : () => setState(() {
                      _qrImage = null;
                      _markDirty();
                    }),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.removeQrImage),
            ),
          ),
        ],
        const SizedBox(height: 8),
        TextField(
          key: const Key('qrAccountNameField'),
          controller: _accountNameController,
          enabled: !readOnly,
          onChanged: (_) => _markDirty(),
          decoration: InputDecoration(
            labelText: l10n.qrAccountName,
            helperText: l10n.qrAccountNameHint,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('qrAccountPhoneField'),
          controller: _accountPhoneController,
          enabled: !readOnly,
          keyboardType: TextInputType.phone,
          onChanged: (_) => _markDirty(),
          decoration: InputDecoration(
            labelText: l10n.qrAccountPhone,
            helperText: l10n.qrAccountPhoneHint,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('qrInstructionsField'),
          controller: _instructionsController,
          enabled: !readOnly,
          maxLines: 2,
          onChanged: (_) => _markDirty(),
          decoration: InputDecoration(
            labelText: l10n.qrInstructions,
            helperText: l10n.qrInstructionsHint,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.notes_outlined),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            key: const Key('onlineBookingSettingsError'),
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('saveOnlineBookingSettings'),
            onPressed: readOnly || _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(l10n.save),
          ),
        ),
      ],
    );
  }
}
