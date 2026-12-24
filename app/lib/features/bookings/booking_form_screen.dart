import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/error_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/mm_time.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_input.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/validators/myanmar_phone.dart';
import '../../data/repositories/booking_repository.dart';
import '../../providers.dart';
import 'widgets/status_chip.dart';
import '../sync/widgets/read_only_banner.dart';

/// Default field fee prefilled for a new booking (editable by the owner).
const int defaultBookingFee = 15000;

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    super.key,
    this.bookingId,
    this.initialDate,
    this.initialStartTime,
    this.initialPastConfirmed = false,
  });

  final String? bookingId;
  final String? initialDate;
  final String? initialStartTime;
  final bool initialPastConfirmed;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _teamController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  late String _date;
  late String _startTime;
  Booking? _existing;
  bool _loading = false;
  bool _saving = false;
  String? _pastConfirmedKey;

  String get _endTime {
    final duration = _existing?.durationMinutes ?? 60;
    return MmtTime.addMinutes(_startTime, duration) ?? _startTime;
  }

  List<String> get _slotOptions {
    return <String>{...MmtTime.hourlySlots(), _startTime}.toList()..sort();
  }

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate ?? MmtTime.today();
    _startTime = widget.initialStartTime ?? '19:00';
    _dateController.text = _date;
    if (widget.initialPastConfirmed) {
      _pastConfirmedKey = _slotKey;
    }

    final bookingId = widget.bookingId;
    if (bookingId != null) {
      _loading = true;
      _load(bookingId);
    } else {
      _priceController.text = defaultBookingFee.toString();
      WidgetsBinding.instance.addPostFrameCallback((_) => _promptPastGate());
    }
  }

  String get _slotKey => '$_date|$_startTime';

  bool get _isPastNew {
    if (_existing != null) return false;
    final start = MmtTime.parseDateTime(_date, _startTime);
    if (start == null) return false;
    return !MmtTime.now().isBefore(start);
  }

  /// Asks the owner to confirm before entering details for a past slot that
  /// was not opened from the day view's confirmation dialog.
  Future<void> _promptPastGate() async {
    if (!mounted || !_isPastNew || _pastConfirmedKey == _slotKey) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.timePassedTitle),
        content: Text(context.l10n.timePassedConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.discard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed == true) {
      setState(() => _pastConfirmedKey = _slotKey);
    } else {
      _close(_date);
    }
  }

  @override
  void dispose() {
    _teamController.dispose();
    _phoneController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _load(String bookingId) async {
    final booking = await ref
        .read(bookingRepositoryProvider)
        .getById(bookingId);

    if (!mounted) return;

    if (booking == null) {
      setState(() => _loading = false);
      _showMessage(context.l10n.bookingNotFound);
      _close(MmtTime.today());
      return;
    }

    setState(() {
      _existing = booking;
      _date = booking.date;
      _startTime = booking.startTime;
      _dateController.text = booking.date;
      _teamController.text = booking.teamName;
      _phoneController.text = booking.phone ?? '';
      _priceController.text = booking.price.toString();
      _depositController.text = booking.deposit?.toString() ?? '';
      _noteController.text = booking.note ?? '';
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final initial = MmtTime.parseDateTime(_date, '00:00');
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.utc(2026),
      firstDate: DateTime.utc(2020),
      lastDate: DateTime.utc(2035),
      helpText: context.l10n.date,
    );

    if (picked == null) return;
    setState(() {
      _date = MmtTime.dateString(picked);
      _dateController.text = _date;
    });
  }

  BookingInput? _buildInput() {
    if (!(_formKey.currentState?.validate() ?? false)) return null;

    final price = int.tryParse(_priceController.text.trim());
    if (price == null) return null;

    final depositText = _depositController.text.trim();
    final deposit = depositText.isEmpty ? null : int.tryParse(depositText);
    if (depositText.isNotEmpty && deposit == null) return null;

    return BookingInput(
      teamName: _teamController.text,
      phone: _phoneController.text,
      date: _date,
      startTime: _startTime,
      endTime: _endTime,
      price: price,
      deposit: deposit,
      note: _noteController.text,
    );
  }

  Future<void> _recordPast(BookingStatus status) async {
    final input = _buildInput();
    if (input == null) return;

    final l10n = context.l10n;
    final needsTimeConfirm = _pastConfirmedKey != _slotKey;
    final hasDeposit = (input.deposit ?? 0) > 0;
    final askRefund = status == BookingStatus.cancelled && hasDeposit;
    var refundDeposit = false;

    if (needsTimeConfirm || askRefund) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Text(
                  needsTimeConfirm
                      ? context.l10n.timePassedTitle
                      : context.l10n.cancelQuestion,
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (needsTimeConfirm) Text(context.l10n.timePassedConfirm),
                    if (askRefund) ...[
                      const SizedBox(height: 8),
                      Text(context.l10n.cancelHint),
                    ],
                    if (askRefund) const SizedBox(height: 4),
                    if (askRefund)
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l10n.depositRefund),
                        value: refundDeposit,
                        onChanged: (value) =>
                            setDialogState(() => refundDeposit = value),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(context.l10n.discard),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(context.l10n.confirm),
                  ),
                ],
              );
            },
          );
        },
      );
      if (confirmed != true || !mounted) return;
      if (needsTimeConfirm) {
        setState(() => _pastConfirmedKey = _slotKey);
      }
    }

    setState(() => _saving = true);
    try {
      final created = await ref
          .read(bookingRepositoryProvider)
          .createPastBooking(
            input,
            status: status,
            refundDeposit: refundDeposit,
          );
      if (!mounted) return;
      _showMessage(
        status == BookingStatus.completed
            ? l10n.bookingCompleted
            : l10n.bookingCancelled,
      );
      _close(created.date);
    } on BookingValidationException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.errors.values.first));
    } on SlotOverlapException catch (error) {
      _showMessage(l10n.slotTaken(error.existing.teamName));
    } on BookingStateException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.message));
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final input = _buildInput();
    if (input == null) return;

    setState(() => _saving = true);

    try {
      final repository = ref.read(bookingRepositoryProvider);
      final isNew = _existing == null;

      if (isNew) {
        await repository.createBooking(input);
      } else {
        await repository.updateBooking(current: _existing!, input: input);
      }

      _showMessage(isNew ? l10n.bookingSaved : l10n.bookingUpdated);
      _close(_date);
    } on BookingValidationException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.errors.values.first));
    } on SlotOverlapException catch (error) {
      _showMessage(l10n.slotTaken(error.existing.teamName));
    } on BookingNotFoundException {
      _showMessage(l10n.bookingNotFound);
    } on BookingStateException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.message));
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _markCompleted() async {
    final booking = _existing;
    if (booking == null) return;
    final l10n = context.l10n;

    setState(() => _saving = true);
    try {
      final updated = await ref
          .read(bookingRepositoryProvider)
          .markCompleted(booking.id);
      if (!mounted) return;
      setState(() {
        _existing = updated;
        _saving = false;
      });
      _showMessage(l10n.bookingCompleted);
    } on BookingStateException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.message));
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _cancelBooking() async {
    final booking = _existing;
    if (booking == null) return;
    final l10n = context.l10n;

    var refundDeposit = false;
    final paidOnline = booking.isPaidOnline;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.cancelQuestion),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paidOnline
                        ? context.l10n.cancelPaidBookingHint
                        : context.l10n.cancelHint,
                  ),
                  if (paidOnline) ...[
                    const SizedBox(height: 12),
                    Container(
                      key: const Key('cancelNoRefundNotice'),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        context.l10n.noRefundNotice,
                        style: TextStyle(
                          color: scheme.onErrorContainer,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (booking.hasDeposit) ...[
                    const SizedBox(height: 12),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.depositRefund),
                      value: refundDeposit,
                      onChanged: (value) =>
                          setDialogState(() => refundDeposit = value),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(context.l10n.discard),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(context.l10n.deleteMatch),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _saving = true);
    try {
      final updated = await ref
          .read(bookingRepositoryProvider)
          .cancelBooking(booking.id, refundDeposit: refundDeposit);
      if (!mounted) return;
      setState(() {
        _existing = updated;
        _saving = false;
      });
      _showMessage(
        paidOnline
            ? l10n.onlineBookingCancelledNoRefundTitle
            : l10n.bookingCancelled,
      );
      _close(updated.date);
    } on BookingStateException catch (error) {
      _showMessage(localizedErrorOf(l10n, error.message));
    } catch (_) {
      _showMessage(l10n.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _close(String date) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/day/$date');
    }
  }

  String _depositLabel(Booking booking) {
    final parts = <String>[];
    if (booking.isPaidOnline) {
      parts.add(
        booking.status == BookingStatus.cancelled
            ? context.l10n.onlineBookingPaidCancelled
            : '${context.l10n.onlinePaidBadge} · ${formatMmk(booking.paidAmount)}',
      );
    }
    if (booking.hasDeposit) {
      final amount = formatMmk(booking.deposit!);
      parts.add(
        booking.status == BookingStatus.cancelled
            ? (booking.depositRefunded == true
                  ? '${context.l10n.depositRefunded} · $amount'
                  : '${context.l10n.depositNotRefunded} · $amount')
            : '${context.l10n.depositShort} · $amount',
      );
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final booking = _existing;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final dayBookings =
        ref.watch(dayBookingsProvider(_date)).value ?? const <Booking>[];
    final readOnly = ref.watch(readOnlyProvider);
    final isPastNew = _isPastNew;
    final takenSlots = <String>{
      for (final other in dayBookings)
        if (other.id != booking?.id && other.status.blocksSlot) other.startTime,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          booking == null ? l10n.newBookingTitle : l10n.editBookingTitle,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  const ReadOnlyBanner(),
                  if (isPastNew) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.pastBookingNotice,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (booking != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusChip(status: booking.status),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _depositLabel(booking),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                          if (booking.hasNoRefund) ...[
                            const SizedBox(height: 8),
                            Text(
                              context.l10n.noRefundNotice,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _teamController,
                    enabled: !readOnly,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l10n.teamName),
                    validator: (value) {
                      final teamName = (value ?? '').trim();
                      if (teamName.isEmpty) return l10n.required;
                      if (teamName.length > 100) return l10n.teamTooLong;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    enabled: !readOnly,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l10n.phone),
                    validator: (value) {
                      final phone = (value ?? '').trim();
                      if (phone.isEmpty) return null;
                      return isValidMyanmarPhone(phone)
                          ? null
                          : l10n.invalidPhone;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    enabled: !readOnly,
                    onTap: readOnly ? null : _pickDate,
                    decoration: InputDecoration(
                      labelText: l10n.date,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _startTime,
                    disabledHint: Text(formatClockTime(_startTime)),
                    decoration: InputDecoration(labelText: l10n.startTime),
                    items: _slotOptions.map((slot) {
                      final taken = takenSlots.contains(slot);
                      final label = formatClockTime(slot);
                      return DropdownMenuItem<String>(
                        value: slot,
                        enabled: !taken,
                        child: Text(
                          taken ? '$label · ${l10n.slotTakenShort}' : label,
                          style: taken
                              ? TextStyle(color: theme.colorScheme.outline)
                              : null,
                        ),
                      );
                    }).toList(),
                    validator: (value) {
                      if (value != null && takenSlots.contains(value)) {
                        return l10n.slotTakenShort;
                      }
                      return null;
                    },
                    onChanged: readOnly
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() => _startTime = value);
                          },
                  ),
                  const SizedBox(height: 12),
                  InputDecorator(
                    decoration: InputDecoration(labelText: l10n.endTime),
                    child: Text(
                      '${formatClockTime(_endTime)} · ${l10n.oneHour}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceController,
                    enabled: !readOnly,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l10n.price),
                    validator: (value) {
                      final price = int.tryParse((value ?? '').trim());
                      if (price == null) return l10n.invalidNumber;
                      if (price < 0) return l10n.nonNegative;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _depositController,
                    enabled: !readOnly,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l10n.deposit),
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return null;
                      final deposit = int.tryParse(text);
                      if (deposit == null) return l10n.invalidNumber;
                      if (deposit < 0) return l10n.nonNegative;
                      final price =
                          int.tryParse(_priceController.text.trim()) ?? 0;
                      if (deposit > price) return l10n.depositTooLarge;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    enabled: !readOnly,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.note,
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (!readOnly) ...[
                    const SizedBox(height: 24),
                    if (isPastNew) ...[
                      FilledButton.icon(
                        onPressed: _saving
                            ? null
                            : () => _recordPast(BookingStatus.completed),
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(l10n.recordCompleted),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _saving
                            ? null
                            : () => _recordPast(BookingStatus.cancelled),
                        icon: const Icon(Icons.event_busy),
                        label: Text(l10n.recordCancelled),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                      ),
                    ] else ...[
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.save),
                      ),
                      if (booking != null &&
                          booking.status != BookingStatus.cancelled) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _saving ? null : _markCompleted,
                          icon: const Icon(Icons.check_circle_outline),
                          label: Text(l10n.markCompleted),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _saving ? null : _cancelBooking,
                          icon: const Icon(Icons.event_busy),
                          label: Text(l10n.deleteMatch),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ],
                ],
              ),
            ),
    );
  }
}
