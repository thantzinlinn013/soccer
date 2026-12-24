// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BookingsTable extends Bookings
    with TableInfo<$BookingsTable, BookingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teamNameMeta = const VerificationMeta(
    'teamName',
  );
  @override
  late final GeneratedColumn<String> teamName = GeneratedColumn<String>(
    'team_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depositMeta = const VerificationMeta(
    'deposit',
  );
  @override
  late final GeneratedColumn<int> deposit = GeneratedColumn<int>(
    'deposit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _depositRefundedMeta = const VerificationMeta(
    'depositRefunded',
  );
  @override
  late final GeneratedColumn<bool> depositRefunded = GeneratedColumn<bool>(
    'deposit_refunded',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deposit_refunded" IN (0, 1))',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('booked'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _paymentStatusMeta = const VerificationMeta(
    'paymentStatus',
  );
  @override
  late final GeneratedColumn<String> paymentStatus = GeneratedColumn<String>(
    'payment_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unpaid'),
  );
  static const VerificationMeta _paidAmountMeta = const VerificationMeta(
    'paidAmount',
  );
  @override
  late final GeneratedColumn<int> paidAmount = GeneratedColumn<int>(
    'paid_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cancelledByMeta = const VerificationMeta(
    'cancelledBy',
  );
  @override
  late final GeneratedColumn<String> cancelledBy = GeneratedColumn<String>(
    'cancelled_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onlineBookingIdMeta = const VerificationMeta(
    'onlineBookingId',
  );
  @override
  late final GeneratedColumn<String> onlineBookingId = GeneratedColumn<String>(
    'online_booking_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    teamName,
    phone,
    date,
    startTime,
    durationMinutes,
    endTime,
    price,
    deposit,
    depositRefunded,
    status,
    completedAt,
    cancelledAt,
    note,
    source,
    paymentStatus,
    paidAmount,
    cancelledBy,
    onlineBookingId,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookings';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('team_name')) {
      context.handle(
        _teamNameMeta,
        teamName.isAcceptableOrUnknown(data['team_name']!, _teamNameMeta),
      );
    } else if (isInserting) {
      context.missing(_teamNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('deposit')) {
      context.handle(
        _depositMeta,
        deposit.isAcceptableOrUnknown(data['deposit']!, _depositMeta),
      );
    }
    if (data.containsKey('deposit_refunded')) {
      context.handle(
        _depositRefundedMeta,
        depositRefunded.isAcceptableOrUnknown(
          data['deposit_refunded']!,
          _depositRefundedMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('payment_status')) {
      context.handle(
        _paymentStatusMeta,
        paymentStatus.isAcceptableOrUnknown(
          data['payment_status']!,
          _paymentStatusMeta,
        ),
      );
    }
    if (data.containsKey('paid_amount')) {
      context.handle(
        _paidAmountMeta,
        paidAmount.isAcceptableOrUnknown(data['paid_amount']!, _paidAmountMeta),
      );
    }
    if (data.containsKey('cancelled_by')) {
      context.handle(
        _cancelledByMeta,
        cancelledBy.isAcceptableOrUnknown(
          data['cancelled_by']!,
          _cancelledByMeta,
        ),
      );
    }
    if (data.containsKey('online_booking_id')) {
      context.handle(
        _onlineBookingIdMeta,
        onlineBookingId.isAcceptableOrUnknown(
          data['online_booking_id']!,
          _onlineBookingIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      teamName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      deposit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deposit'],
      ),
      depositRefunded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deposit_refunded'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      paymentStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_status'],
      )!,
      paidAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_amount'],
      )!,
      cancelledBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancelled_by'],
      ),
      onlineBookingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}online_booking_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $BookingsTable createAlias(String alias) {
    return $BookingsTable(attachedDatabase, alias);
  }
}

class BookingRow extends DataClass implements Insertable<BookingRow> {
  final String id;
  final String teamName;
  final String? phone;
  final String date;
  final String startTime;
  final int durationMinutes;
  final String endTime;
  final int price;
  final int? deposit;
  final bool? depositRefunded;
  final String status;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? note;

  /// `manual` | `online` (server-owned for online bookings).
  final String source;

  /// `unpaid` | `paid`.
  final String paymentStatus;
  final int paidAmount;

  /// `owner` | `client` for cancelled bookings.
  final String? cancelledBy;
  final String? onlineBookingId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  final String? lastError;
  const BookingRow({
    required this.id,
    required this.teamName,
    this.phone,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.endTime,
    required this.price,
    this.deposit,
    this.depositRefunded,
    required this.status,
    this.completedAt,
    this.cancelledAt,
    this.note,
    required this.source,
    required this.paymentStatus,
    required this.paidAmount,
    this.cancelledBy,
    this.onlineBookingId,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['team_name'] = Variable<String>(teamName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['date'] = Variable<String>(date);
    map['start_time'] = Variable<String>(startTime);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['end_time'] = Variable<String>(endTime);
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || deposit != null) {
      map['deposit'] = Variable<int>(deposit);
    }
    if (!nullToAbsent || depositRefunded != null) {
      map['deposit_refunded'] = Variable<bool>(depositRefunded);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['source'] = Variable<String>(source);
    map['payment_status'] = Variable<String>(paymentStatus);
    map['paid_amount'] = Variable<int>(paidAmount);
    if (!nullToAbsent || cancelledBy != null) {
      map['cancelled_by'] = Variable<String>(cancelledBy);
    }
    if (!nullToAbsent || onlineBookingId != null) {
      map['online_booking_id'] = Variable<String>(onlineBookingId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  BookingsCompanion toCompanion(bool nullToAbsent) {
    return BookingsCompanion(
      id: Value(id),
      teamName: Value(teamName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      date: Value(date),
      startTime: Value(startTime),
      durationMinutes: Value(durationMinutes),
      endTime: Value(endTime),
      price: Value(price),
      deposit: deposit == null && nullToAbsent
          ? const Value.absent()
          : Value(deposit),
      depositRefunded: depositRefunded == null && nullToAbsent
          ? const Value.absent()
          : Value(depositRefunded),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      source: Value(source),
      paymentStatus: Value(paymentStatus),
      paidAmount: Value(paidAmount),
      cancelledBy: cancelledBy == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledBy),
      onlineBookingId: onlineBookingId == null && nullToAbsent
          ? const Value.absent()
          : Value(onlineBookingId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory BookingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookingRow(
      id: serializer.fromJson<String>(json['id']),
      teamName: serializer.fromJson<String>(json['teamName']),
      phone: serializer.fromJson<String?>(json['phone']),
      date: serializer.fromJson<String>(json['date']),
      startTime: serializer.fromJson<String>(json['startTime']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      endTime: serializer.fromJson<String>(json['endTime']),
      price: serializer.fromJson<int>(json['price']),
      deposit: serializer.fromJson<int?>(json['deposit']),
      depositRefunded: serializer.fromJson<bool?>(json['depositRefunded']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      note: serializer.fromJson<String?>(json['note']),
      source: serializer.fromJson<String>(json['source']),
      paymentStatus: serializer.fromJson<String>(json['paymentStatus']),
      paidAmount: serializer.fromJson<int>(json['paidAmount']),
      cancelledBy: serializer.fromJson<String?>(json['cancelledBy']),
      onlineBookingId: serializer.fromJson<String?>(json['onlineBookingId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'teamName': serializer.toJson<String>(teamName),
      'phone': serializer.toJson<String?>(phone),
      'date': serializer.toJson<String>(date),
      'startTime': serializer.toJson<String>(startTime),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'endTime': serializer.toJson<String>(endTime),
      'price': serializer.toJson<int>(price),
      'deposit': serializer.toJson<int?>(deposit),
      'depositRefunded': serializer.toJson<bool?>(depositRefunded),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'note': serializer.toJson<String?>(note),
      'source': serializer.toJson<String>(source),
      'paymentStatus': serializer.toJson<String>(paymentStatus),
      'paidAmount': serializer.toJson<int>(paidAmount),
      'cancelledBy': serializer.toJson<String?>(cancelledBy),
      'onlineBookingId': serializer.toJson<String?>(onlineBookingId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  BookingRow copyWith({
    String? id,
    String? teamName,
    Value<String?> phone = const Value.absent(),
    String? date,
    String? startTime,
    int? durationMinutes,
    String? endTime,
    int? price,
    Value<int?> deposit = const Value.absent(),
    Value<bool?> depositRefunded = const Value.absent(),
    String? status,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? source,
    String? paymentStatus,
    int? paidAmount,
    Value<String?> cancelledBy = const Value.absent(),
    Value<String?> onlineBookingId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    Value<String?> lastError = const Value.absent(),
  }) => BookingRow(
    id: id ?? this.id,
    teamName: teamName ?? this.teamName,
    phone: phone.present ? phone.value : this.phone,
    date: date ?? this.date,
    startTime: startTime ?? this.startTime,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    endTime: endTime ?? this.endTime,
    price: price ?? this.price,
    deposit: deposit.present ? deposit.value : this.deposit,
    depositRefunded: depositRefunded.present
        ? depositRefunded.value
        : this.depositRefunded,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    note: note.present ? note.value : this.note,
    source: source ?? this.source,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    paidAmount: paidAmount ?? this.paidAmount,
    cancelledBy: cancelledBy.present ? cancelledBy.value : this.cancelledBy,
    onlineBookingId: onlineBookingId.present
        ? onlineBookingId.value
        : this.onlineBookingId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  BookingRow copyWithCompanion(BookingsCompanion data) {
    return BookingRow(
      id: data.id.present ? data.id.value : this.id,
      teamName: data.teamName.present ? data.teamName.value : this.teamName,
      phone: data.phone.present ? data.phone.value : this.phone,
      date: data.date.present ? data.date.value : this.date,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      price: data.price.present ? data.price.value : this.price,
      deposit: data.deposit.present ? data.deposit.value : this.deposit,
      depositRefunded: data.depositRefunded.present
          ? data.depositRefunded.value
          : this.depositRefunded,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
      note: data.note.present ? data.note.value : this.note,
      source: data.source.present ? data.source.value : this.source,
      paymentStatus: data.paymentStatus.present
          ? data.paymentStatus.value
          : this.paymentStatus,
      paidAmount: data.paidAmount.present
          ? data.paidAmount.value
          : this.paidAmount,
      cancelledBy: data.cancelledBy.present
          ? data.cancelledBy.value
          : this.cancelledBy,
      onlineBookingId: data.onlineBookingId.present
          ? data.onlineBookingId.value
          : this.onlineBookingId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookingRow(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('phone: $phone, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('endTime: $endTime, ')
          ..write('price: $price, ')
          ..write('deposit: $deposit, ')
          ..write('depositRefunded: $depositRefunded, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('cancelledBy: $cancelledBy, ')
          ..write('onlineBookingId: $onlineBookingId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    teamName,
    phone,
    date,
    startTime,
    durationMinutes,
    endTime,
    price,
    deposit,
    depositRefunded,
    status,
    completedAt,
    cancelledAt,
    note,
    source,
    paymentStatus,
    paidAmount,
    cancelledBy,
    onlineBookingId,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookingRow &&
          other.id == this.id &&
          other.teamName == this.teamName &&
          other.phone == this.phone &&
          other.date == this.date &&
          other.startTime == this.startTime &&
          other.durationMinutes == this.durationMinutes &&
          other.endTime == this.endTime &&
          other.price == this.price &&
          other.deposit == this.deposit &&
          other.depositRefunded == this.depositRefunded &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.cancelledAt == this.cancelledAt &&
          other.note == this.note &&
          other.source == this.source &&
          other.paymentStatus == this.paymentStatus &&
          other.paidAmount == this.paidAmount &&
          other.cancelledBy == this.cancelledBy &&
          other.onlineBookingId == this.onlineBookingId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus &&
          other.lastError == this.lastError);
}

class BookingsCompanion extends UpdateCompanion<BookingRow> {
  final Value<String> id;
  final Value<String> teamName;
  final Value<String?> phone;
  final Value<String> date;
  final Value<String> startTime;
  final Value<int> durationMinutes;
  final Value<String> endTime;
  final Value<int> price;
  final Value<int?> deposit;
  final Value<bool?> depositRefunded;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> cancelledAt;
  final Value<String?> note;
  final Value<String> source;
  final Value<String> paymentStatus;
  final Value<int> paidAmount;
  final Value<String?> cancelledBy;
  final Value<String?> onlineBookingId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<String?> lastError;
  final Value<int> rowid;
  const BookingsCompanion({
    this.id = const Value.absent(),
    this.teamName = const Value.absent(),
    this.phone = const Value.absent(),
    this.date = const Value.absent(),
    this.startTime = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.endTime = const Value.absent(),
    this.price = const Value.absent(),
    this.deposit = const Value.absent(),
    this.depositRefunded = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.paymentStatus = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.cancelledBy = const Value.absent(),
    this.onlineBookingId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookingsCompanion.insert({
    required String id,
    required String teamName,
    this.phone = const Value.absent(),
    required String date,
    required String startTime,
    this.durationMinutes = const Value.absent(),
    required String endTime,
    required int price,
    this.deposit = const Value.absent(),
    this.depositRefunded = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.paymentStatus = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.cancelledBy = const Value.absent(),
    this.onlineBookingId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       teamName = Value(teamName),
       date = Value(date),
       startTime = Value(startTime),
       endTime = Value(endTime),
       price = Value(price),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookingRow> custom({
    Expression<String>? id,
    Expression<String>? teamName,
    Expression<String>? phone,
    Expression<String>? date,
    Expression<String>? startTime,
    Expression<int>? durationMinutes,
    Expression<String>? endTime,
    Expression<int>? price,
    Expression<int>? deposit,
    Expression<bool>? depositRefunded,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? cancelledAt,
    Expression<String>? note,
    Expression<String>? source,
    Expression<String>? paymentStatus,
    Expression<int>? paidAmount,
    Expression<String>? cancelledBy,
    Expression<String>? onlineBookingId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (teamName != null) 'team_name': teamName,
      if (phone != null) 'phone': phone,
      if (date != null) 'date': date,
      if (startTime != null) 'start_time': startTime,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (endTime != null) 'end_time': endTime,
      if (price != null) 'price': price,
      if (deposit != null) 'deposit': deposit,
      if (depositRefunded != null) 'deposit_refunded': depositRefunded,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (note != null) 'note': note,
      if (source != null) 'source': source,
      if (paymentStatus != null) 'payment_status': paymentStatus,
      if (paidAmount != null) 'paid_amount': paidAmount,
      if (cancelledBy != null) 'cancelled_by': cancelledBy,
      if (onlineBookingId != null) 'online_booking_id': onlineBookingId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookingsCompanion copyWith({
    Value<String>? id,
    Value<String>? teamName,
    Value<String?>? phone,
    Value<String>? date,
    Value<String>? startTime,
    Value<int>? durationMinutes,
    Value<String>? endTime,
    Value<int>? price,
    Value<int?>? deposit,
    Value<bool?>? depositRefunded,
    Value<String>? status,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? cancelledAt,
    Value<String?>? note,
    Value<String>? source,
    Value<String>? paymentStatus,
    Value<int>? paidAmount,
    Value<String?>? cancelledBy,
    Value<String?>? onlineBookingId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return BookingsCompanion(
      id: id ?? this.id,
      teamName: teamName ?? this.teamName,
      phone: phone ?? this.phone,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      endTime: endTime ?? this.endTime,
      price: price ?? this.price,
      deposit: deposit ?? this.deposit,
      depositRefunded: depositRefunded ?? this.depositRefunded,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      note: note ?? this.note,
      source: source ?? this.source,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAmount: paidAmount ?? this.paidAmount,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      onlineBookingId: onlineBookingId ?? this.onlineBookingId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (teamName.present) {
      map['team_name'] = Variable<String>(teamName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (deposit.present) {
      map['deposit'] = Variable<int>(deposit.value);
    }
    if (depositRefunded.present) {
      map['deposit_refunded'] = Variable<bool>(depositRefunded.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (paymentStatus.present) {
      map['payment_status'] = Variable<String>(paymentStatus.value);
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<int>(paidAmount.value);
    }
    if (cancelledBy.present) {
      map['cancelled_by'] = Variable<String>(cancelledBy.value);
    }
    if (onlineBookingId.present) {
      map['online_booking_id'] = Variable<String>(onlineBookingId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookingsCompanion(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('phone: $phone, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('endTime: $endTime, ')
          ..write('price: $price, ')
          ..write('deposit: $deposit, ')
          ..write('depositRefunded: $depositRefunded, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('cancelledBy: $cancelledBy, ')
          ..write('onlineBookingId: $onlineBookingId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OnlineBookingsTable extends OnlineBookings
    with TableInfo<$OnlineBookingsTable, OnlineBookingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnlineBookingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teamNameMeta = const VerificationMeta(
    'teamName',
  );
  @override
  late final GeneratedColumn<String> teamName = GeneratedColumn<String>(
    'team_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('awaiting_payment'),
  );
  static const VerificationMeta _holdExpiresAtMeta = const VerificationMeta(
    'holdExpiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> holdExpiresAt =
      GeneratedColumn<DateTime>(
        'hold_expires_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _paymentJsonMeta = const VerificationMeta(
    'paymentJson',
  );
  @override
  late final GeneratedColumn<String> paymentJson = GeneratedColumn<String>(
    'payment_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewNoteMeta = const VerificationMeta(
    'reviewNote',
  );
  @override
  late final GeneratedColumn<String> reviewNote = GeneratedColumn<String>(
    'review_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookingIdMeta = const VerificationMeta(
    'bookingId',
  );
  @override
  late final GeneratedColumn<String> bookingId = GeneratedColumn<String>(
    'booking_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledByMeta = const VerificationMeta(
    'cancelledBy',
  );
  @override
  late final GeneratedColumn<String> cancelledBy = GeneratedColumn<String>(
    'cancelled_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noRefundMeta = const VerificationMeta(
    'noRefund',
  );
  @override
  late final GeneratedColumn<bool> noRefund = GeneratedColumn<bool>(
    'no_refund',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("no_refund" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noRefundNoticeMeta = const VerificationMeta(
    'noRefundNotice',
  );
  @override
  late final GeneratedColumn<String> noRefundNotice = GeneratedColumn<String>(
    'no_refund_notice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    teamName,
    phone,
    date,
    startTime,
    durationMinutes,
    endTime,
    price,
    status,
    holdExpiresAt,
    paymentJson,
    reviewNote,
    reviewedAt,
    bookingId,
    cancelledAt,
    cancelledBy,
    noRefund,
    noRefundNotice,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'online_bookings';
  @override
  VerificationContext validateIntegrity(
    Insertable<OnlineBookingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('team_name')) {
      context.handle(
        _teamNameMeta,
        teamName.isAcceptableOrUnknown(data['team_name']!, _teamNameMeta),
      );
    } else if (isInserting) {
      context.missing(_teamNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('hold_expires_at')) {
      context.handle(
        _holdExpiresAtMeta,
        holdExpiresAt.isAcceptableOrUnknown(
          data['hold_expires_at']!,
          _holdExpiresAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_holdExpiresAtMeta);
    }
    if (data.containsKey('payment_json')) {
      context.handle(
        _paymentJsonMeta,
        paymentJson.isAcceptableOrUnknown(
          data['payment_json']!,
          _paymentJsonMeta,
        ),
      );
    }
    if (data.containsKey('review_note')) {
      context.handle(
        _reviewNoteMeta,
        reviewNote.isAcceptableOrUnknown(data['review_note']!, _reviewNoteMeta),
      );
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    }
    if (data.containsKey('booking_id')) {
      context.handle(
        _bookingIdMeta,
        bookingId.isAcceptableOrUnknown(data['booking_id']!, _bookingIdMeta),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    if (data.containsKey('cancelled_by')) {
      context.handle(
        _cancelledByMeta,
        cancelledBy.isAcceptableOrUnknown(
          data['cancelled_by']!,
          _cancelledByMeta,
        ),
      );
    }
    if (data.containsKey('no_refund')) {
      context.handle(
        _noRefundMeta,
        noRefund.isAcceptableOrUnknown(data['no_refund']!, _noRefundMeta),
      );
    }
    if (data.containsKey('no_refund_notice')) {
      context.handle(
        _noRefundNoticeMeta,
        noRefundNotice.isAcceptableOrUnknown(
          data['no_refund_notice']!,
          _noRefundNoticeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OnlineBookingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnlineBookingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      teamName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      holdExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hold_expires_at'],
      )!,
      paymentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_json'],
      ),
      reviewNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_note'],
      ),
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      ),
      bookingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}booking_id'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
      cancelledBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancelled_by'],
      ),
      noRefund: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}no_refund'],
      )!,
      noRefundNotice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_refund_notice'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OnlineBookingsTable createAlias(String alias) {
    return $OnlineBookingsTable(attachedDatabase, alias);
  }
}

class OnlineBookingRow extends DataClass
    implements Insertable<OnlineBookingRow> {
  final String id;
  final String teamName;
  final String phone;
  final String date;
  final String startTime;
  final int durationMinutes;
  final String endTime;
  final int price;
  final String status;
  final DateTime holdExpiresAt;
  final String? paymentJson;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final String? bookingId;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final bool noRefund;
  final String? noRefundNotice;
  final DateTime createdAt;
  final DateTime updatedAt;
  const OnlineBookingRow({
    required this.id,
    required this.teamName,
    required this.phone,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.endTime,
    required this.price,
    required this.status,
    required this.holdExpiresAt,
    this.paymentJson,
    this.reviewNote,
    this.reviewedAt,
    this.bookingId,
    this.cancelledAt,
    this.cancelledBy,
    required this.noRefund,
    this.noRefundNotice,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['team_name'] = Variable<String>(teamName);
    map['phone'] = Variable<String>(phone);
    map['date'] = Variable<String>(date);
    map['start_time'] = Variable<String>(startTime);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['end_time'] = Variable<String>(endTime);
    map['price'] = Variable<int>(price);
    map['status'] = Variable<String>(status);
    map['hold_expires_at'] = Variable<DateTime>(holdExpiresAt);
    if (!nullToAbsent || paymentJson != null) {
      map['payment_json'] = Variable<String>(paymentJson);
    }
    if (!nullToAbsent || reviewNote != null) {
      map['review_note'] = Variable<String>(reviewNote);
    }
    if (!nullToAbsent || reviewedAt != null) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    }
    if (!nullToAbsent || bookingId != null) {
      map['booking_id'] = Variable<String>(bookingId);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    if (!nullToAbsent || cancelledBy != null) {
      map['cancelled_by'] = Variable<String>(cancelledBy);
    }
    map['no_refund'] = Variable<bool>(noRefund);
    if (!nullToAbsent || noRefundNotice != null) {
      map['no_refund_notice'] = Variable<String>(noRefundNotice);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OnlineBookingsCompanion toCompanion(bool nullToAbsent) {
    return OnlineBookingsCompanion(
      id: Value(id),
      teamName: Value(teamName),
      phone: Value(phone),
      date: Value(date),
      startTime: Value(startTime),
      durationMinutes: Value(durationMinutes),
      endTime: Value(endTime),
      price: Value(price),
      status: Value(status),
      holdExpiresAt: Value(holdExpiresAt),
      paymentJson: paymentJson == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentJson),
      reviewNote: reviewNote == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewNote),
      reviewedAt: reviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedAt),
      bookingId: bookingId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookingId),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      cancelledBy: cancelledBy == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledBy),
      noRefund: Value(noRefund),
      noRefundNotice: noRefundNotice == null && nullToAbsent
          ? const Value.absent()
          : Value(noRefundNotice),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OnlineBookingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnlineBookingRow(
      id: serializer.fromJson<String>(json['id']),
      teamName: serializer.fromJson<String>(json['teamName']),
      phone: serializer.fromJson<String>(json['phone']),
      date: serializer.fromJson<String>(json['date']),
      startTime: serializer.fromJson<String>(json['startTime']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      endTime: serializer.fromJson<String>(json['endTime']),
      price: serializer.fromJson<int>(json['price']),
      status: serializer.fromJson<String>(json['status']),
      holdExpiresAt: serializer.fromJson<DateTime>(json['holdExpiresAt']),
      paymentJson: serializer.fromJson<String?>(json['paymentJson']),
      reviewNote: serializer.fromJson<String?>(json['reviewNote']),
      reviewedAt: serializer.fromJson<DateTime?>(json['reviewedAt']),
      bookingId: serializer.fromJson<String?>(json['bookingId']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      cancelledBy: serializer.fromJson<String?>(json['cancelledBy']),
      noRefund: serializer.fromJson<bool>(json['noRefund']),
      noRefundNotice: serializer.fromJson<String?>(json['noRefundNotice']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'teamName': serializer.toJson<String>(teamName),
      'phone': serializer.toJson<String>(phone),
      'date': serializer.toJson<String>(date),
      'startTime': serializer.toJson<String>(startTime),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'endTime': serializer.toJson<String>(endTime),
      'price': serializer.toJson<int>(price),
      'status': serializer.toJson<String>(status),
      'holdExpiresAt': serializer.toJson<DateTime>(holdExpiresAt),
      'paymentJson': serializer.toJson<String?>(paymentJson),
      'reviewNote': serializer.toJson<String?>(reviewNote),
      'reviewedAt': serializer.toJson<DateTime?>(reviewedAt),
      'bookingId': serializer.toJson<String?>(bookingId),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'cancelledBy': serializer.toJson<String?>(cancelledBy),
      'noRefund': serializer.toJson<bool>(noRefund),
      'noRefundNotice': serializer.toJson<String?>(noRefundNotice),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OnlineBookingRow copyWith({
    String? id,
    String? teamName,
    String? phone,
    String? date,
    String? startTime,
    int? durationMinutes,
    String? endTime,
    int? price,
    String? status,
    DateTime? holdExpiresAt,
    Value<String?> paymentJson = const Value.absent(),
    Value<String?> reviewNote = const Value.absent(),
    Value<DateTime?> reviewedAt = const Value.absent(),
    Value<String?> bookingId = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
    Value<String?> cancelledBy = const Value.absent(),
    bool? noRefund,
    Value<String?> noRefundNotice = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => OnlineBookingRow(
    id: id ?? this.id,
    teamName: teamName ?? this.teamName,
    phone: phone ?? this.phone,
    date: date ?? this.date,
    startTime: startTime ?? this.startTime,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    endTime: endTime ?? this.endTime,
    price: price ?? this.price,
    status: status ?? this.status,
    holdExpiresAt: holdExpiresAt ?? this.holdExpiresAt,
    paymentJson: paymentJson.present ? paymentJson.value : this.paymentJson,
    reviewNote: reviewNote.present ? reviewNote.value : this.reviewNote,
    reviewedAt: reviewedAt.present ? reviewedAt.value : this.reviewedAt,
    bookingId: bookingId.present ? bookingId.value : this.bookingId,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    cancelledBy: cancelledBy.present ? cancelledBy.value : this.cancelledBy,
    noRefund: noRefund ?? this.noRefund,
    noRefundNotice: noRefundNotice.present
        ? noRefundNotice.value
        : this.noRefundNotice,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OnlineBookingRow copyWithCompanion(OnlineBookingsCompanion data) {
    return OnlineBookingRow(
      id: data.id.present ? data.id.value : this.id,
      teamName: data.teamName.present ? data.teamName.value : this.teamName,
      phone: data.phone.present ? data.phone.value : this.phone,
      date: data.date.present ? data.date.value : this.date,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      price: data.price.present ? data.price.value : this.price,
      status: data.status.present ? data.status.value : this.status,
      holdExpiresAt: data.holdExpiresAt.present
          ? data.holdExpiresAt.value
          : this.holdExpiresAt,
      paymentJson: data.paymentJson.present
          ? data.paymentJson.value
          : this.paymentJson,
      reviewNote: data.reviewNote.present
          ? data.reviewNote.value
          : this.reviewNote,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      bookingId: data.bookingId.present ? data.bookingId.value : this.bookingId,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
      cancelledBy: data.cancelledBy.present
          ? data.cancelledBy.value
          : this.cancelledBy,
      noRefund: data.noRefund.present ? data.noRefund.value : this.noRefund,
      noRefundNotice: data.noRefundNotice.present
          ? data.noRefundNotice.value
          : this.noRefundNotice,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingRow(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('phone: $phone, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('endTime: $endTime, ')
          ..write('price: $price, ')
          ..write('status: $status, ')
          ..write('holdExpiresAt: $holdExpiresAt, ')
          ..write('paymentJson: $paymentJson, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('bookingId: $bookingId, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelledBy: $cancelledBy, ')
          ..write('noRefund: $noRefund, ')
          ..write('noRefundNotice: $noRefundNotice, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    teamName,
    phone,
    date,
    startTime,
    durationMinutes,
    endTime,
    price,
    status,
    holdExpiresAt,
    paymentJson,
    reviewNote,
    reviewedAt,
    bookingId,
    cancelledAt,
    cancelledBy,
    noRefund,
    noRefundNotice,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnlineBookingRow &&
          other.id == this.id &&
          other.teamName == this.teamName &&
          other.phone == this.phone &&
          other.date == this.date &&
          other.startTime == this.startTime &&
          other.durationMinutes == this.durationMinutes &&
          other.endTime == this.endTime &&
          other.price == this.price &&
          other.status == this.status &&
          other.holdExpiresAt == this.holdExpiresAt &&
          other.paymentJson == this.paymentJson &&
          other.reviewNote == this.reviewNote &&
          other.reviewedAt == this.reviewedAt &&
          other.bookingId == this.bookingId &&
          other.cancelledAt == this.cancelledAt &&
          other.cancelledBy == this.cancelledBy &&
          other.noRefund == this.noRefund &&
          other.noRefundNotice == this.noRefundNotice &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OnlineBookingsCompanion extends UpdateCompanion<OnlineBookingRow> {
  final Value<String> id;
  final Value<String> teamName;
  final Value<String> phone;
  final Value<String> date;
  final Value<String> startTime;
  final Value<int> durationMinutes;
  final Value<String> endTime;
  final Value<int> price;
  final Value<String> status;
  final Value<DateTime> holdExpiresAt;
  final Value<String?> paymentJson;
  final Value<String?> reviewNote;
  final Value<DateTime?> reviewedAt;
  final Value<String?> bookingId;
  final Value<DateTime?> cancelledAt;
  final Value<String?> cancelledBy;
  final Value<bool> noRefund;
  final Value<String?> noRefundNotice;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OnlineBookingsCompanion({
    this.id = const Value.absent(),
    this.teamName = const Value.absent(),
    this.phone = const Value.absent(),
    this.date = const Value.absent(),
    this.startTime = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.endTime = const Value.absent(),
    this.price = const Value.absent(),
    this.status = const Value.absent(),
    this.holdExpiresAt = const Value.absent(),
    this.paymentJson = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.bookingId = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelledBy = const Value.absent(),
    this.noRefund = const Value.absent(),
    this.noRefundNotice = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OnlineBookingsCompanion.insert({
    required String id,
    required String teamName,
    required String phone,
    required String date,
    required String startTime,
    this.durationMinutes = const Value.absent(),
    required String endTime,
    required int price,
    this.status = const Value.absent(),
    required DateTime holdExpiresAt,
    this.paymentJson = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.bookingId = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelledBy = const Value.absent(),
    this.noRefund = const Value.absent(),
    this.noRefundNotice = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       teamName = Value(teamName),
       phone = Value(phone),
       date = Value(date),
       startTime = Value(startTime),
       endTime = Value(endTime),
       price = Value(price),
       holdExpiresAt = Value(holdExpiresAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OnlineBookingRow> custom({
    Expression<String>? id,
    Expression<String>? teamName,
    Expression<String>? phone,
    Expression<String>? date,
    Expression<String>? startTime,
    Expression<int>? durationMinutes,
    Expression<String>? endTime,
    Expression<int>? price,
    Expression<String>? status,
    Expression<DateTime>? holdExpiresAt,
    Expression<String>? paymentJson,
    Expression<String>? reviewNote,
    Expression<DateTime>? reviewedAt,
    Expression<String>? bookingId,
    Expression<DateTime>? cancelledAt,
    Expression<String>? cancelledBy,
    Expression<bool>? noRefund,
    Expression<String>? noRefundNotice,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (teamName != null) 'team_name': teamName,
      if (phone != null) 'phone': phone,
      if (date != null) 'date': date,
      if (startTime != null) 'start_time': startTime,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (endTime != null) 'end_time': endTime,
      if (price != null) 'price': price,
      if (status != null) 'status': status,
      if (holdExpiresAt != null) 'hold_expires_at': holdExpiresAt,
      if (paymentJson != null) 'payment_json': paymentJson,
      if (reviewNote != null) 'review_note': reviewNote,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (bookingId != null) 'booking_id': bookingId,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (cancelledBy != null) 'cancelled_by': cancelledBy,
      if (noRefund != null) 'no_refund': noRefund,
      if (noRefundNotice != null) 'no_refund_notice': noRefundNotice,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OnlineBookingsCompanion copyWith({
    Value<String>? id,
    Value<String>? teamName,
    Value<String>? phone,
    Value<String>? date,
    Value<String>? startTime,
    Value<int>? durationMinutes,
    Value<String>? endTime,
    Value<int>? price,
    Value<String>? status,
    Value<DateTime>? holdExpiresAt,
    Value<String?>? paymentJson,
    Value<String?>? reviewNote,
    Value<DateTime?>? reviewedAt,
    Value<String?>? bookingId,
    Value<DateTime?>? cancelledAt,
    Value<String?>? cancelledBy,
    Value<bool>? noRefund,
    Value<String?>? noRefundNotice,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OnlineBookingsCompanion(
      id: id ?? this.id,
      teamName: teamName ?? this.teamName,
      phone: phone ?? this.phone,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      endTime: endTime ?? this.endTime,
      price: price ?? this.price,
      status: status ?? this.status,
      holdExpiresAt: holdExpiresAt ?? this.holdExpiresAt,
      paymentJson: paymentJson ?? this.paymentJson,
      reviewNote: reviewNote ?? this.reviewNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      bookingId: bookingId ?? this.bookingId,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      noRefund: noRefund ?? this.noRefund,
      noRefundNotice: noRefundNotice ?? this.noRefundNotice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (teamName.present) {
      map['team_name'] = Variable<String>(teamName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (holdExpiresAt.present) {
      map['hold_expires_at'] = Variable<DateTime>(holdExpiresAt.value);
    }
    if (paymentJson.present) {
      map['payment_json'] = Variable<String>(paymentJson.value);
    }
    if (reviewNote.present) {
      map['review_note'] = Variable<String>(reviewNote.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (bookingId.present) {
      map['booking_id'] = Variable<String>(bookingId.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (cancelledBy.present) {
      map['cancelled_by'] = Variable<String>(cancelledBy.value);
    }
    if (noRefund.present) {
      map['no_refund'] = Variable<bool>(noRefund.value);
    }
    if (noRefundNotice.present) {
      map['no_refund_notice'] = Variable<String>(noRefundNotice.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingsCompanion(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('phone: $phone, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('endTime: $endTime, ')
          ..write('price: $price, ')
          ..write('status: $status, ')
          ..write('holdExpiresAt: $holdExpiresAt, ')
          ..write('paymentJson: $paymentJson, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('bookingId: $bookingId, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelledBy: $cancelledBy, ')
          ..write('noRefund: $noRefund, ')
          ..write('noRefundNotice: $noRefundNotice, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OnlineBookingNoticesTable extends OnlineBookingNotices
    with TableInfo<$OnlineBookingNoticesTable, OnlineBookingNoticeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnlineBookingNoticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teamNameMeta = const VerificationMeta(
    'teamName',
  );
  @override
  late final GeneratedColumn<String> teamName = GeneratedColumn<String>(
    'team_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deleteReasonMeta = const VerificationMeta(
    'deleteReason',
  );
  @override
  late final GeneratedColumn<String> deleteReason = GeneratedColumn<String>(
    'delete_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    teamName,
    date,
    startTime,
    endTime,
    deleteReason,
    deletedAt,
    dismissedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'online_booking_notices';
  @override
  VerificationContext validateIntegrity(
    Insertable<OnlineBookingNoticeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('team_name')) {
      context.handle(
        _teamNameMeta,
        teamName.isAcceptableOrUnknown(data['team_name']!, _teamNameMeta),
      );
    } else if (isInserting) {
      context.missing(_teamNameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('delete_reason')) {
      context.handle(
        _deleteReasonMeta,
        deleteReason.isAcceptableOrUnknown(
          data['delete_reason']!,
          _deleteReasonMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OnlineBookingNoticeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnlineBookingNoticeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      teamName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team_name'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
      deleteReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delete_reason'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      ),
    );
  }

  @override
  $OnlineBookingNoticesTable createAlias(String alias) {
    return $OnlineBookingNoticesTable(attachedDatabase, alias);
  }
}

class OnlineBookingNoticeRow extends DataClass
    implements Insertable<OnlineBookingNoticeRow> {
  /// Online booking id; one notice per auto-deleted request.
  final String id;
  final String teamName;
  final String date;
  final String startTime;
  final String endTime;
  final String? deleteReason;
  final DateTime deletedAt;
  final DateTime? dismissedAt;
  const OnlineBookingNoticeRow({
    required this.id,
    required this.teamName,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.deleteReason,
    required this.deletedAt,
    this.dismissedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['team_name'] = Variable<String>(teamName);
    map['date'] = Variable<String>(date);
    map['start_time'] = Variable<String>(startTime);
    map['end_time'] = Variable<String>(endTime);
    if (!nullToAbsent || deleteReason != null) {
      map['delete_reason'] = Variable<String>(deleteReason);
    }
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    if (!nullToAbsent || dismissedAt != null) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    }
    return map;
  }

  OnlineBookingNoticesCompanion toCompanion(bool nullToAbsent) {
    return OnlineBookingNoticesCompanion(
      id: Value(id),
      teamName: Value(teamName),
      date: Value(date),
      startTime: Value(startTime),
      endTime: Value(endTime),
      deleteReason: deleteReason == null && nullToAbsent
          ? const Value.absent()
          : Value(deleteReason),
      deletedAt: Value(deletedAt),
      dismissedAt: dismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dismissedAt),
    );
  }

  factory OnlineBookingNoticeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnlineBookingNoticeRow(
      id: serializer.fromJson<String>(json['id']),
      teamName: serializer.fromJson<String>(json['teamName']),
      date: serializer.fromJson<String>(json['date']),
      startTime: serializer.fromJson<String>(json['startTime']),
      endTime: serializer.fromJson<String>(json['endTime']),
      deleteReason: serializer.fromJson<String?>(json['deleteReason']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
      dismissedAt: serializer.fromJson<DateTime?>(json['dismissedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'teamName': serializer.toJson<String>(teamName),
      'date': serializer.toJson<String>(date),
      'startTime': serializer.toJson<String>(startTime),
      'endTime': serializer.toJson<String>(endTime),
      'deleteReason': serializer.toJson<String?>(deleteReason),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
      'dismissedAt': serializer.toJson<DateTime?>(dismissedAt),
    };
  }

  OnlineBookingNoticeRow copyWith({
    String? id,
    String? teamName,
    String? date,
    String? startTime,
    String? endTime,
    Value<String?> deleteReason = const Value.absent(),
    DateTime? deletedAt,
    Value<DateTime?> dismissedAt = const Value.absent(),
  }) => OnlineBookingNoticeRow(
    id: id ?? this.id,
    teamName: teamName ?? this.teamName,
    date: date ?? this.date,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    deleteReason: deleteReason.present ? deleteReason.value : this.deleteReason,
    deletedAt: deletedAt ?? this.deletedAt,
    dismissedAt: dismissedAt.present ? dismissedAt.value : this.dismissedAt,
  );
  OnlineBookingNoticeRow copyWithCompanion(OnlineBookingNoticesCompanion data) {
    return OnlineBookingNoticeRow(
      id: data.id.present ? data.id.value : this.id,
      teamName: data.teamName.present ? data.teamName.value : this.teamName,
      date: data.date.present ? data.date.value : this.date,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      deleteReason: data.deleteReason.present
          ? data.deleteReason.value
          : this.deleteReason,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingNoticeRow(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('deleteReason: $deleteReason, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dismissedAt: $dismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    teamName,
    date,
    startTime,
    endTime,
    deleteReason,
    deletedAt,
    dismissedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnlineBookingNoticeRow &&
          other.id == this.id &&
          other.teamName == this.teamName &&
          other.date == this.date &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.deleteReason == this.deleteReason &&
          other.deletedAt == this.deletedAt &&
          other.dismissedAt == this.dismissedAt);
}

class OnlineBookingNoticesCompanion
    extends UpdateCompanion<OnlineBookingNoticeRow> {
  final Value<String> id;
  final Value<String> teamName;
  final Value<String> date;
  final Value<String> startTime;
  final Value<String> endTime;
  final Value<String?> deleteReason;
  final Value<DateTime> deletedAt;
  final Value<DateTime?> dismissedAt;
  final Value<int> rowid;
  const OnlineBookingNoticesCompanion({
    this.id = const Value.absent(),
    this.teamName = const Value.absent(),
    this.date = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.deleteReason = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OnlineBookingNoticesCompanion.insert({
    required String id,
    required String teamName,
    required String date,
    required String startTime,
    required String endTime,
    this.deleteReason = const Value.absent(),
    required DateTime deletedAt,
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       teamName = Value(teamName),
       date = Value(date),
       startTime = Value(startTime),
       endTime = Value(endTime),
       deletedAt = Value(deletedAt);
  static Insertable<OnlineBookingNoticeRow> custom({
    Expression<String>? id,
    Expression<String>? teamName,
    Expression<String>? date,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<String>? deleteReason,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? dismissedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (teamName != null) 'team_name': teamName,
      if (date != null) 'date': date,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (deleteReason != null) 'delete_reason': deleteReason,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OnlineBookingNoticesCompanion copyWith({
    Value<String>? id,
    Value<String>? teamName,
    Value<String>? date,
    Value<String>? startTime,
    Value<String>? endTime,
    Value<String?>? deleteReason,
    Value<DateTime>? deletedAt,
    Value<DateTime?>? dismissedAt,
    Value<int>? rowid,
  }) {
    return OnlineBookingNoticesCompanion(
      id: id ?? this.id,
      teamName: teamName ?? this.teamName,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      deleteReason: deleteReason ?? this.deleteReason,
      deletedAt: deletedAt ?? this.deletedAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (teamName.present) {
      map['team_name'] = Variable<String>(teamName.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (deleteReason.present) {
      map['delete_reason'] = Variable<String>(deleteReason.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingNoticesCompanion(')
          ..write('id: $id, ')
          ..write('teamName: $teamName, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('deleteReason: $deleteReason, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OnlineBookingAlertsTable extends OnlineBookingAlerts
    with TableInfo<$OnlineBookingAlertsTable, OnlineBookingAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnlineBookingAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookingIdMeta = const VerificationMeta(
    'bookingId',
  );
  @override
  late final GeneratedColumn<String> bookingId = GeneratedColumn<String>(
    'booking_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta(
    'notifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> notifiedAt = GeneratedColumn<DateTime>(
    'notified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [bookingId, notifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'online_booking_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<OnlineBookingAlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('booking_id')) {
      context.handle(
        _bookingIdMeta,
        bookingId.isAcceptableOrUnknown(data['booking_id']!, _bookingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookingIdMeta);
    }
    if (data.containsKey('notified_at')) {
      context.handle(
        _notifiedAtMeta,
        notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_notifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookingId};
  @override
  OnlineBookingAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnlineBookingAlertRow(
      bookingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}booking_id'],
      )!,
      notifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}notified_at'],
      )!,
    );
  }

  @override
  $OnlineBookingAlertsTable createAlias(String alias) {
    return $OnlineBookingAlertsTable(attachedDatabase, alias);
  }
}

class OnlineBookingAlertRow extends DataClass
    implements Insertable<OnlineBookingAlertRow> {
  /// Local dedupe log for phone notifications of pending review requests.
  final String bookingId;
  final DateTime notifiedAt;
  const OnlineBookingAlertRow({
    required this.bookingId,
    required this.notifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['booking_id'] = Variable<String>(bookingId);
    map['notified_at'] = Variable<DateTime>(notifiedAt);
    return map;
  }

  OnlineBookingAlertsCompanion toCompanion(bool nullToAbsent) {
    return OnlineBookingAlertsCompanion(
      bookingId: Value(bookingId),
      notifiedAt: Value(notifiedAt),
    );
  }

  factory OnlineBookingAlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnlineBookingAlertRow(
      bookingId: serializer.fromJson<String>(json['bookingId']),
      notifiedAt: serializer.fromJson<DateTime>(json['notifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookingId': serializer.toJson<String>(bookingId),
      'notifiedAt': serializer.toJson<DateTime>(notifiedAt),
    };
  }

  OnlineBookingAlertRow copyWith({String? bookingId, DateTime? notifiedAt}) =>
      OnlineBookingAlertRow(
        bookingId: bookingId ?? this.bookingId,
        notifiedAt: notifiedAt ?? this.notifiedAt,
      );
  OnlineBookingAlertRow copyWithCompanion(OnlineBookingAlertsCompanion data) {
    return OnlineBookingAlertRow(
      bookingId: data.bookingId.present ? data.bookingId.value : this.bookingId,
      notifiedAt: data.notifiedAt.present
          ? data.notifiedAt.value
          : this.notifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingAlertRow(')
          ..write('bookingId: $bookingId, ')
          ..write('notifiedAt: $notifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookingId, notifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnlineBookingAlertRow &&
          other.bookingId == this.bookingId &&
          other.notifiedAt == this.notifiedAt);
}

class OnlineBookingAlertsCompanion
    extends UpdateCompanion<OnlineBookingAlertRow> {
  final Value<String> bookingId;
  final Value<DateTime> notifiedAt;
  final Value<int> rowid;
  const OnlineBookingAlertsCompanion({
    this.bookingId = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OnlineBookingAlertsCompanion.insert({
    required String bookingId,
    required DateTime notifiedAt,
    this.rowid = const Value.absent(),
  }) : bookingId = Value(bookingId),
       notifiedAt = Value(notifiedAt);
  static Insertable<OnlineBookingAlertRow> custom({
    Expression<String>? bookingId,
    Expression<DateTime>? notifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookingId != null) 'booking_id': bookingId,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OnlineBookingAlertsCompanion copyWith({
    Value<String>? bookingId,
    Value<DateTime>? notifiedAt,
    Value<int>? rowid,
  }) {
    return OnlineBookingAlertsCompanion(
      bookingId: bookingId ?? this.bookingId,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookingId.present) {
      map['booking_id'] = Variable<String>(bookingId.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<DateTime>(notifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnlineBookingAlertsCompanion(')
          ..write('bookingId: $bookingId, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    category,
    amount,
    note,
    deletedAt,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final String date;
  final String category;
  final int amount;
  final String? note;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  final String? lastError;
  const ExpenseRow({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    this.note,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      date: Value(date),
      category: Value(category),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String?>(note),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  ExpenseRow copyWith({
    String? id,
    String? date,
    String? category,
    int? amount,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    Value<String?> lastError = const Value.absent(),
  }) => ExpenseRow(
    id: id ?? this.id,
    date: date ?? this.date,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  ExpenseRow copyWithCompanion(ExpensesCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    category,
    amount,
    note,
    deletedAt,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus &&
          other.lastError == this.lastError);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> category;
  final Value<int> amount;
  final Value<String?> note;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<String?> lastError;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required String date,
    required String category,
    required int amount,
    this.note = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       category = Value(category),
       amount = Value(amount),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? category,
    Expression<int>? amount,
    Expression<String>? note,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String>? category,
    Value<int>? amount,
    Value<String?>? note,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    deletedAt,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategoryRow extends DataClass
    implements Insertable<ExpenseCategoryRow> {
  final String id;
  final String name;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  final String? lastError;
  const ExpenseCategoryRow({
    required this.id,
    required this.name,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory ExpenseCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  ExpenseCategoryRow copyWith({
    String? id,
    String? name,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    Value<String?> lastError = const Value.absent(),
  }) => ExpenseCategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  ExpenseCategoryRow copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    deletedAt,
    createdAt,
    updatedAt,
    syncStatus,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus &&
          other.lastError == this.lastError);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<String?> lastError;
  final Value<int> rowid;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    required String id,
    required String name,
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExpenseCategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('app-settings'),
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinUpdatedAtMeta = const VerificationMeta(
    'pinUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pinUpdatedAt = GeneratedColumn<DateTime>(
    'pin_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveryCodeHashMeta = const VerificationMeta(
    'recoveryCodeHash',
  );
  @override
  late final GeneratedColumn<String> recoveryCodeHash = GeneratedColumn<String>(
    'recovery_code_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveryCodeSaltMeta = const VerificationMeta(
    'recoveryCodeSalt',
  );
  @override
  late final GeneratedColumn<String> recoveryCodeSalt = GeneratedColumn<String>(
    'recovery_code_salt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveryCodeCreatedAtMeta =
      const VerificationMeta('recoveryCodeCreatedAt');
  @override
  late final GeneratedColumn<DateTime> recoveryCodeCreatedAt =
      GeneratedColumn<DateTime>(
        'recovery_code_created_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _biometricEnabledMeta = const VerificationMeta(
    'biometricEnabled',
  );
  @override
  late final GeneratedColumn<bool> biometricEnabled = GeneratedColumn<bool>(
    'biometric_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("biometric_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _failedAttemptsMeta = const VerificationMeta(
    'failedAttempts',
  );
  @override
  late final GeneratedColumn<int> failedAttempts = GeneratedColumn<int>(
    'failed_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockUntilMeta = const VerificationMeta(
    'lockUntil',
  );
  @override
  late final GeneratedColumn<DateTime> lockUntil = GeneratedColumn<DateTime>(
    'lock_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _slotMinutesMeta = const VerificationMeta(
    'slotMinutes',
  );
  @override
  late final GeneratedColumn<int> slotMinutes = GeneratedColumn<int>(
    'slot_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _defaultPriceMeta = const VerificationMeta(
    'defaultPrice',
  );
  @override
  late final GeneratedColumn<int> defaultPrice = GeneratedColumn<int>(
    'default_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('my'),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _ownerPhoneMeta = const VerificationMeta(
    'ownerPhone',
  );
  @override
  late final GeneratedColumn<String> ownerPhone = GeneratedColumn<String>(
    'owner_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountPhoneMeta = const VerificationMeta(
    'accountPhone',
  );
  @override
  late final GeneratedColumn<String> accountPhone = GeneratedColumn<String>(
    'account_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerNameMeta = const VerificationMeta(
    'ownerName',
  );
  @override
  late final GeneratedColumn<String> ownerName = GeneratedColumn<String>(
    'owner_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publicIdMeta = const VerificationMeta(
    'publicId',
  );
  @override
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
    'public_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onlineBookingEnabledMeta =
      const VerificationMeta('onlineBookingEnabled');
  @override
  late final GeneratedColumn<bool> onlineBookingEnabled = GeneratedColumn<bool>(
    'online_booking_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("online_booking_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _onlineBookingPriceMeta =
      const VerificationMeta('onlineBookingPrice');
  @override
  late final GeneratedColumn<int> onlineBookingPrice = GeneratedColumn<int>(
    'online_booking_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentAccountNameMeta =
      const VerificationMeta('paymentAccountName');
  @override
  late final GeneratedColumn<String> paymentAccountName =
      GeneratedColumn<String>(
        'payment_account_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _paymentAccountPhoneMeta =
      const VerificationMeta('paymentAccountPhone');
  @override
  late final GeneratedColumn<String> paymentAccountPhone =
      GeneratedColumn<String>(
        'payment_account_phone',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _paymentQrImageMeta = const VerificationMeta(
    'paymentQrImage',
  );
  @override
  late final GeneratedColumn<String> paymentQrImage = GeneratedColumn<String>(
    'payment_qr_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentInstructionsMeta =
      const VerificationMeta('paymentInstructions');
  @override
  late final GeneratedColumn<String> paymentInstructions =
      GeneratedColumn<String>(
        'payment_instructions',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _subscriptionPlanMeta = const VerificationMeta(
    'subscriptionPlan',
  );
  @override
  late final GeneratedColumn<String> subscriptionPlan = GeneratedColumn<String>(
    'subscription_plan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionMonthsMeta =
      const VerificationMeta('subscriptionMonths');
  @override
  late final GeneratedColumn<int> subscriptionMonths = GeneratedColumn<int>(
    'subscription_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionExpiresAtMeta =
      const VerificationMeta('subscriptionExpiresAt');
  @override
  late final GeneratedColumn<DateTime> subscriptionExpiresAt =
      GeneratedColumn<DateTime>(
        'subscription_expires_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _accessModeMeta = const VerificationMeta(
    'accessMode',
  );
  @override
  late final GeneratedColumn<String> accessMode = GeneratedColumn<String>(
    'access_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pinHash,
    pinSalt,
    pinUpdatedAt,
    recoveryCodeHash,
    recoveryCodeSalt,
    recoveryCodeCreatedAt,
    biometricEnabled,
    failedAttempts,
    lockUntil,
    currency,
    slotMinutes,
    defaultPrice,
    language,
    themeMode,
    ownerPhone,
    accountPhone,
    ownerName,
    fieldName,
    publicId,
    onlineBookingEnabled,
    onlineBookingPrice,
    paymentAccountName,
    paymentAccountPhone,
    paymentQrImage,
    paymentInstructions,
    subscriptionPlan,
    subscriptionMonths,
    subscriptionExpiresAt,
    accessMode,
    schemaVersion,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    }
    if (data.containsKey('pin_updated_at')) {
      context.handle(
        _pinUpdatedAtMeta,
        pinUpdatedAt.isAcceptableOrUnknown(
          data['pin_updated_at']!,
          _pinUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('recovery_code_hash')) {
      context.handle(
        _recoveryCodeHashMeta,
        recoveryCodeHash.isAcceptableOrUnknown(
          data['recovery_code_hash']!,
          _recoveryCodeHashMeta,
        ),
      );
    }
    if (data.containsKey('recovery_code_salt')) {
      context.handle(
        _recoveryCodeSaltMeta,
        recoveryCodeSalt.isAcceptableOrUnknown(
          data['recovery_code_salt']!,
          _recoveryCodeSaltMeta,
        ),
      );
    }
    if (data.containsKey('recovery_code_created_at')) {
      context.handle(
        _recoveryCodeCreatedAtMeta,
        recoveryCodeCreatedAt.isAcceptableOrUnknown(
          data['recovery_code_created_at']!,
          _recoveryCodeCreatedAtMeta,
        ),
      );
    }
    if (data.containsKey('biometric_enabled')) {
      context.handle(
        _biometricEnabledMeta,
        biometricEnabled.isAcceptableOrUnknown(
          data['biometric_enabled']!,
          _biometricEnabledMeta,
        ),
      );
    }
    if (data.containsKey('failed_attempts')) {
      context.handle(
        _failedAttemptsMeta,
        failedAttempts.isAcceptableOrUnknown(
          data['failed_attempts']!,
          _failedAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('lock_until')) {
      context.handle(
        _lockUntilMeta,
        lockUntil.isAcceptableOrUnknown(data['lock_until']!, _lockUntilMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('slot_minutes')) {
      context.handle(
        _slotMinutesMeta,
        slotMinutes.isAcceptableOrUnknown(
          data['slot_minutes']!,
          _slotMinutesMeta,
        ),
      );
    }
    if (data.containsKey('default_price')) {
      context.handle(
        _defaultPriceMeta,
        defaultPrice.isAcceptableOrUnknown(
          data['default_price']!,
          _defaultPriceMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('owner_phone')) {
      context.handle(
        _ownerPhoneMeta,
        ownerPhone.isAcceptableOrUnknown(data['owner_phone']!, _ownerPhoneMeta),
      );
    }
    if (data.containsKey('account_phone')) {
      context.handle(
        _accountPhoneMeta,
        accountPhone.isAcceptableOrUnknown(
          data['account_phone']!,
          _accountPhoneMeta,
        ),
      );
    }
    if (data.containsKey('owner_name')) {
      context.handle(
        _ownerNameMeta,
        ownerName.isAcceptableOrUnknown(data['owner_name']!, _ownerNameMeta),
      );
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    }
    if (data.containsKey('public_id')) {
      context.handle(
        _publicIdMeta,
        publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta),
      );
    }
    if (data.containsKey('online_booking_enabled')) {
      context.handle(
        _onlineBookingEnabledMeta,
        onlineBookingEnabled.isAcceptableOrUnknown(
          data['online_booking_enabled']!,
          _onlineBookingEnabledMeta,
        ),
      );
    }
    if (data.containsKey('online_booking_price')) {
      context.handle(
        _onlineBookingPriceMeta,
        onlineBookingPrice.isAcceptableOrUnknown(
          data['online_booking_price']!,
          _onlineBookingPriceMeta,
        ),
      );
    }
    if (data.containsKey('payment_account_name')) {
      context.handle(
        _paymentAccountNameMeta,
        paymentAccountName.isAcceptableOrUnknown(
          data['payment_account_name']!,
          _paymentAccountNameMeta,
        ),
      );
    }
    if (data.containsKey('payment_account_phone')) {
      context.handle(
        _paymentAccountPhoneMeta,
        paymentAccountPhone.isAcceptableOrUnknown(
          data['payment_account_phone']!,
          _paymentAccountPhoneMeta,
        ),
      );
    }
    if (data.containsKey('payment_qr_image')) {
      context.handle(
        _paymentQrImageMeta,
        paymentQrImage.isAcceptableOrUnknown(
          data['payment_qr_image']!,
          _paymentQrImageMeta,
        ),
      );
    }
    if (data.containsKey('payment_instructions')) {
      context.handle(
        _paymentInstructionsMeta,
        paymentInstructions.isAcceptableOrUnknown(
          data['payment_instructions']!,
          _paymentInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('subscription_plan')) {
      context.handle(
        _subscriptionPlanMeta,
        subscriptionPlan.isAcceptableOrUnknown(
          data['subscription_plan']!,
          _subscriptionPlanMeta,
        ),
      );
    }
    if (data.containsKey('subscription_months')) {
      context.handle(
        _subscriptionMonthsMeta,
        subscriptionMonths.isAcceptableOrUnknown(
          data['subscription_months']!,
          _subscriptionMonthsMeta,
        ),
      );
    }
    if (data.containsKey('subscription_expires_at')) {
      context.handle(
        _subscriptionExpiresAtMeta,
        subscriptionExpiresAt.isAcceptableOrUnknown(
          data['subscription_expires_at']!,
          _subscriptionExpiresAtMeta,
        ),
      );
    }
    if (data.containsKey('access_mode')) {
      context.handle(
        _accessModeMeta,
        accessMode.isAcceptableOrUnknown(data['access_mode']!, _accessModeMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      ),
      pinUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pin_updated_at'],
      ),
      recoveryCodeHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery_code_hash'],
      ),
      recoveryCodeSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery_code_salt'],
      ),
      recoveryCodeCreatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recovery_code_created_at'],
      ),
      biometricEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}biometric_enabled'],
      )!,
      failedAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_attempts'],
      )!,
      lockUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lock_until'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      slotMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_minutes'],
      )!,
      defaultPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_price'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      ownerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_phone'],
      ),
      accountPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_phone'],
      ),
      ownerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_name'],
      ),
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      ),
      publicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_id'],
      ),
      onlineBookingEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}online_booking_enabled'],
      )!,
      onlineBookingPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}online_booking_price'],
      ),
      paymentAccountName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_account_name'],
      ),
      paymentAccountPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_account_phone'],
      ),
      paymentQrImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_qr_image'],
      ),
      paymentInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_instructions'],
      ),
      subscriptionPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_plan'],
      ),
      subscriptionMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_months'],
      ),
      subscriptionExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}subscription_expires_at'],
      ),
      accessMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_mode'],
      ),
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String id;
  final String? pinHash;
  final String? pinSalt;
  final DateTime? pinUpdatedAt;
  final String? recoveryCodeHash;
  final String? recoveryCodeSalt;
  final DateTime? recoveryCodeCreatedAt;
  final bool biometricEnabled;
  final int failedAttempts;
  final DateTime? lockUntil;
  final String currency;
  final int slotMinutes;
  final int? defaultPrice;
  final String language;
  final String themeMode;
  final String? ownerPhone;
  final String? accountPhone;
  final String? ownerName;
  final String? fieldName;
  final String? publicId;
  final bool onlineBookingEnabled;
  final int? onlineBookingPrice;
  final String? paymentAccountName;
  final String? paymentAccountPhone;
  final String? paymentQrImage;
  final String? paymentInstructions;
  final String? subscriptionPlan;
  final int? subscriptionMonths;
  final DateTime? subscriptionExpiresAt;
  final String? accessMode;
  final int schemaVersion;
  final DateTime updatedAt;
  const AppSetting({
    required this.id,
    this.pinHash,
    this.pinSalt,
    this.pinUpdatedAt,
    this.recoveryCodeHash,
    this.recoveryCodeSalt,
    this.recoveryCodeCreatedAt,
    required this.biometricEnabled,
    required this.failedAttempts,
    this.lockUntil,
    required this.currency,
    required this.slotMinutes,
    this.defaultPrice,
    required this.language,
    required this.themeMode,
    this.ownerPhone,
    this.accountPhone,
    this.ownerName,
    this.fieldName,
    this.publicId,
    required this.onlineBookingEnabled,
    this.onlineBookingPrice,
    this.paymentAccountName,
    this.paymentAccountPhone,
    this.paymentQrImage,
    this.paymentInstructions,
    this.subscriptionPlan,
    this.subscriptionMonths,
    this.subscriptionExpiresAt,
    this.accessMode,
    required this.schemaVersion,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    if (!nullToAbsent || pinSalt != null) {
      map['pin_salt'] = Variable<String>(pinSalt);
    }
    if (!nullToAbsent || pinUpdatedAt != null) {
      map['pin_updated_at'] = Variable<DateTime>(pinUpdatedAt);
    }
    if (!nullToAbsent || recoveryCodeHash != null) {
      map['recovery_code_hash'] = Variable<String>(recoveryCodeHash);
    }
    if (!nullToAbsent || recoveryCodeSalt != null) {
      map['recovery_code_salt'] = Variable<String>(recoveryCodeSalt);
    }
    if (!nullToAbsent || recoveryCodeCreatedAt != null) {
      map['recovery_code_created_at'] = Variable<DateTime>(
        recoveryCodeCreatedAt,
      );
    }
    map['biometric_enabled'] = Variable<bool>(biometricEnabled);
    map['failed_attempts'] = Variable<int>(failedAttempts);
    if (!nullToAbsent || lockUntil != null) {
      map['lock_until'] = Variable<DateTime>(lockUntil);
    }
    map['currency'] = Variable<String>(currency);
    map['slot_minutes'] = Variable<int>(slotMinutes);
    if (!nullToAbsent || defaultPrice != null) {
      map['default_price'] = Variable<int>(defaultPrice);
    }
    map['language'] = Variable<String>(language);
    map['theme_mode'] = Variable<String>(themeMode);
    if (!nullToAbsent || ownerPhone != null) {
      map['owner_phone'] = Variable<String>(ownerPhone);
    }
    if (!nullToAbsent || accountPhone != null) {
      map['account_phone'] = Variable<String>(accountPhone);
    }
    if (!nullToAbsent || ownerName != null) {
      map['owner_name'] = Variable<String>(ownerName);
    }
    if (!nullToAbsent || fieldName != null) {
      map['field_name'] = Variable<String>(fieldName);
    }
    if (!nullToAbsent || publicId != null) {
      map['public_id'] = Variable<String>(publicId);
    }
    map['online_booking_enabled'] = Variable<bool>(onlineBookingEnabled);
    if (!nullToAbsent || onlineBookingPrice != null) {
      map['online_booking_price'] = Variable<int>(onlineBookingPrice);
    }
    if (!nullToAbsent || paymentAccountName != null) {
      map['payment_account_name'] = Variable<String>(paymentAccountName);
    }
    if (!nullToAbsent || paymentAccountPhone != null) {
      map['payment_account_phone'] = Variable<String>(paymentAccountPhone);
    }
    if (!nullToAbsent || paymentQrImage != null) {
      map['payment_qr_image'] = Variable<String>(paymentQrImage);
    }
    if (!nullToAbsent || paymentInstructions != null) {
      map['payment_instructions'] = Variable<String>(paymentInstructions);
    }
    if (!nullToAbsent || subscriptionPlan != null) {
      map['subscription_plan'] = Variable<String>(subscriptionPlan);
    }
    if (!nullToAbsent || subscriptionMonths != null) {
      map['subscription_months'] = Variable<int>(subscriptionMonths);
    }
    if (!nullToAbsent || subscriptionExpiresAt != null) {
      map['subscription_expires_at'] = Variable<DateTime>(
        subscriptionExpiresAt,
      );
    }
    if (!nullToAbsent || accessMode != null) {
      map['access_mode'] = Variable<String>(accessMode);
    }
    map['schema_version'] = Variable<int>(schemaVersion);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      pinSalt: pinSalt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinSalt),
      pinUpdatedAt: pinUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinUpdatedAt),
      recoveryCodeHash: recoveryCodeHash == null && nullToAbsent
          ? const Value.absent()
          : Value(recoveryCodeHash),
      recoveryCodeSalt: recoveryCodeSalt == null && nullToAbsent
          ? const Value.absent()
          : Value(recoveryCodeSalt),
      recoveryCodeCreatedAt: recoveryCodeCreatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(recoveryCodeCreatedAt),
      biometricEnabled: Value(biometricEnabled),
      failedAttempts: Value(failedAttempts),
      lockUntil: lockUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(lockUntil),
      currency: Value(currency),
      slotMinutes: Value(slotMinutes),
      defaultPrice: defaultPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultPrice),
      language: Value(language),
      themeMode: Value(themeMode),
      ownerPhone: ownerPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerPhone),
      accountPhone: accountPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(accountPhone),
      ownerName: ownerName == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerName),
      fieldName: fieldName == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldName),
      publicId: publicId == null && nullToAbsent
          ? const Value.absent()
          : Value(publicId),
      onlineBookingEnabled: Value(onlineBookingEnabled),
      onlineBookingPrice: onlineBookingPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(onlineBookingPrice),
      paymentAccountName: paymentAccountName == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentAccountName),
      paymentAccountPhone: paymentAccountPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentAccountPhone),
      paymentQrImage: paymentQrImage == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentQrImage),
      paymentInstructions: paymentInstructions == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentInstructions),
      subscriptionPlan: subscriptionPlan == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionPlan),
      subscriptionMonths: subscriptionMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionMonths),
      subscriptionExpiresAt: subscriptionExpiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionExpiresAt),
      accessMode: accessMode == null && nullToAbsent
          ? const Value.absent()
          : Value(accessMode),
      schemaVersion: Value(schemaVersion),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<String>(json['id']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      pinSalt: serializer.fromJson<String?>(json['pinSalt']),
      pinUpdatedAt: serializer.fromJson<DateTime?>(json['pinUpdatedAt']),
      recoveryCodeHash: serializer.fromJson<String?>(json['recoveryCodeHash']),
      recoveryCodeSalt: serializer.fromJson<String?>(json['recoveryCodeSalt']),
      recoveryCodeCreatedAt: serializer.fromJson<DateTime?>(
        json['recoveryCodeCreatedAt'],
      ),
      biometricEnabled: serializer.fromJson<bool>(json['biometricEnabled']),
      failedAttempts: serializer.fromJson<int>(json['failedAttempts']),
      lockUntil: serializer.fromJson<DateTime?>(json['lockUntil']),
      currency: serializer.fromJson<String>(json['currency']),
      slotMinutes: serializer.fromJson<int>(json['slotMinutes']),
      defaultPrice: serializer.fromJson<int?>(json['defaultPrice']),
      language: serializer.fromJson<String>(json['language']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      ownerPhone: serializer.fromJson<String?>(json['ownerPhone']),
      accountPhone: serializer.fromJson<String?>(json['accountPhone']),
      ownerName: serializer.fromJson<String?>(json['ownerName']),
      fieldName: serializer.fromJson<String?>(json['fieldName']),
      publicId: serializer.fromJson<String?>(json['publicId']),
      onlineBookingEnabled: serializer.fromJson<bool>(
        json['onlineBookingEnabled'],
      ),
      onlineBookingPrice: serializer.fromJson<int?>(json['onlineBookingPrice']),
      paymentAccountName: serializer.fromJson<String?>(
        json['paymentAccountName'],
      ),
      paymentAccountPhone: serializer.fromJson<String?>(
        json['paymentAccountPhone'],
      ),
      paymentQrImage: serializer.fromJson<String?>(json['paymentQrImage']),
      paymentInstructions: serializer.fromJson<String?>(
        json['paymentInstructions'],
      ),
      subscriptionPlan: serializer.fromJson<String?>(json['subscriptionPlan']),
      subscriptionMonths: serializer.fromJson<int?>(json['subscriptionMonths']),
      subscriptionExpiresAt: serializer.fromJson<DateTime?>(
        json['subscriptionExpiresAt'],
      ),
      accessMode: serializer.fromJson<String?>(json['accessMode']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pinHash': serializer.toJson<String?>(pinHash),
      'pinSalt': serializer.toJson<String?>(pinSalt),
      'pinUpdatedAt': serializer.toJson<DateTime?>(pinUpdatedAt),
      'recoveryCodeHash': serializer.toJson<String?>(recoveryCodeHash),
      'recoveryCodeSalt': serializer.toJson<String?>(recoveryCodeSalt),
      'recoveryCodeCreatedAt': serializer.toJson<DateTime?>(
        recoveryCodeCreatedAt,
      ),
      'biometricEnabled': serializer.toJson<bool>(biometricEnabled),
      'failedAttempts': serializer.toJson<int>(failedAttempts),
      'lockUntil': serializer.toJson<DateTime?>(lockUntil),
      'currency': serializer.toJson<String>(currency),
      'slotMinutes': serializer.toJson<int>(slotMinutes),
      'defaultPrice': serializer.toJson<int?>(defaultPrice),
      'language': serializer.toJson<String>(language),
      'themeMode': serializer.toJson<String>(themeMode),
      'ownerPhone': serializer.toJson<String?>(ownerPhone),
      'accountPhone': serializer.toJson<String?>(accountPhone),
      'ownerName': serializer.toJson<String?>(ownerName),
      'fieldName': serializer.toJson<String?>(fieldName),
      'publicId': serializer.toJson<String?>(publicId),
      'onlineBookingEnabled': serializer.toJson<bool>(onlineBookingEnabled),
      'onlineBookingPrice': serializer.toJson<int?>(onlineBookingPrice),
      'paymentAccountName': serializer.toJson<String?>(paymentAccountName),
      'paymentAccountPhone': serializer.toJson<String?>(paymentAccountPhone),
      'paymentQrImage': serializer.toJson<String?>(paymentQrImage),
      'paymentInstructions': serializer.toJson<String?>(paymentInstructions),
      'subscriptionPlan': serializer.toJson<String?>(subscriptionPlan),
      'subscriptionMonths': serializer.toJson<int?>(subscriptionMonths),
      'subscriptionExpiresAt': serializer.toJson<DateTime?>(
        subscriptionExpiresAt,
      ),
      'accessMode': serializer.toJson<String?>(accessMode),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSetting copyWith({
    String? id,
    Value<String?> pinHash = const Value.absent(),
    Value<String?> pinSalt = const Value.absent(),
    Value<DateTime?> pinUpdatedAt = const Value.absent(),
    Value<String?> recoveryCodeHash = const Value.absent(),
    Value<String?> recoveryCodeSalt = const Value.absent(),
    Value<DateTime?> recoveryCodeCreatedAt = const Value.absent(),
    bool? biometricEnabled,
    int? failedAttempts,
    Value<DateTime?> lockUntil = const Value.absent(),
    String? currency,
    int? slotMinutes,
    Value<int?> defaultPrice = const Value.absent(),
    String? language,
    String? themeMode,
    Value<String?> ownerPhone = const Value.absent(),
    Value<String?> accountPhone = const Value.absent(),
    Value<String?> ownerName = const Value.absent(),
    Value<String?> fieldName = const Value.absent(),
    Value<String?> publicId = const Value.absent(),
    bool? onlineBookingEnabled,
    Value<int?> onlineBookingPrice = const Value.absent(),
    Value<String?> paymentAccountName = const Value.absent(),
    Value<String?> paymentAccountPhone = const Value.absent(),
    Value<String?> paymentQrImage = const Value.absent(),
    Value<String?> paymentInstructions = const Value.absent(),
    Value<String?> subscriptionPlan = const Value.absent(),
    Value<int?> subscriptionMonths = const Value.absent(),
    Value<DateTime?> subscriptionExpiresAt = const Value.absent(),
    Value<String?> accessMode = const Value.absent(),
    int? schemaVersion,
    DateTime? updatedAt,
  }) => AppSetting(
    id: id ?? this.id,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    pinSalt: pinSalt.present ? pinSalt.value : this.pinSalt,
    pinUpdatedAt: pinUpdatedAt.present ? pinUpdatedAt.value : this.pinUpdatedAt,
    recoveryCodeHash: recoveryCodeHash.present
        ? recoveryCodeHash.value
        : this.recoveryCodeHash,
    recoveryCodeSalt: recoveryCodeSalt.present
        ? recoveryCodeSalt.value
        : this.recoveryCodeSalt,
    recoveryCodeCreatedAt: recoveryCodeCreatedAt.present
        ? recoveryCodeCreatedAt.value
        : this.recoveryCodeCreatedAt,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    lockUntil: lockUntil.present ? lockUntil.value : this.lockUntil,
    currency: currency ?? this.currency,
    slotMinutes: slotMinutes ?? this.slotMinutes,
    defaultPrice: defaultPrice.present ? defaultPrice.value : this.defaultPrice,
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    ownerPhone: ownerPhone.present ? ownerPhone.value : this.ownerPhone,
    accountPhone: accountPhone.present ? accountPhone.value : this.accountPhone,
    ownerName: ownerName.present ? ownerName.value : this.ownerName,
    fieldName: fieldName.present ? fieldName.value : this.fieldName,
    publicId: publicId.present ? publicId.value : this.publicId,
    onlineBookingEnabled: onlineBookingEnabled ?? this.onlineBookingEnabled,
    onlineBookingPrice: onlineBookingPrice.present
        ? onlineBookingPrice.value
        : this.onlineBookingPrice,
    paymentAccountName: paymentAccountName.present
        ? paymentAccountName.value
        : this.paymentAccountName,
    paymentAccountPhone: paymentAccountPhone.present
        ? paymentAccountPhone.value
        : this.paymentAccountPhone,
    paymentQrImage: paymentQrImage.present
        ? paymentQrImage.value
        : this.paymentQrImage,
    paymentInstructions: paymentInstructions.present
        ? paymentInstructions.value
        : this.paymentInstructions,
    subscriptionPlan: subscriptionPlan.present
        ? subscriptionPlan.value
        : this.subscriptionPlan,
    subscriptionMonths: subscriptionMonths.present
        ? subscriptionMonths.value
        : this.subscriptionMonths,
    subscriptionExpiresAt: subscriptionExpiresAt.present
        ? subscriptionExpiresAt.value
        : this.subscriptionExpiresAt,
    accessMode: accessMode.present ? accessMode.value : this.accessMode,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSetting copyWithCompanion(SettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      pinUpdatedAt: data.pinUpdatedAt.present
          ? data.pinUpdatedAt.value
          : this.pinUpdatedAt,
      recoveryCodeHash: data.recoveryCodeHash.present
          ? data.recoveryCodeHash.value
          : this.recoveryCodeHash,
      recoveryCodeSalt: data.recoveryCodeSalt.present
          ? data.recoveryCodeSalt.value
          : this.recoveryCodeSalt,
      recoveryCodeCreatedAt: data.recoveryCodeCreatedAt.present
          ? data.recoveryCodeCreatedAt.value
          : this.recoveryCodeCreatedAt,
      biometricEnabled: data.biometricEnabled.present
          ? data.biometricEnabled.value
          : this.biometricEnabled,
      failedAttempts: data.failedAttempts.present
          ? data.failedAttempts.value
          : this.failedAttempts,
      lockUntil: data.lockUntil.present ? data.lockUntil.value : this.lockUntil,
      currency: data.currency.present ? data.currency.value : this.currency,
      slotMinutes: data.slotMinutes.present
          ? data.slotMinutes.value
          : this.slotMinutes,
      defaultPrice: data.defaultPrice.present
          ? data.defaultPrice.value
          : this.defaultPrice,
      language: data.language.present ? data.language.value : this.language,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      ownerPhone: data.ownerPhone.present
          ? data.ownerPhone.value
          : this.ownerPhone,
      accountPhone: data.accountPhone.present
          ? data.accountPhone.value
          : this.accountPhone,
      ownerName: data.ownerName.present ? data.ownerName.value : this.ownerName,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      onlineBookingEnabled: data.onlineBookingEnabled.present
          ? data.onlineBookingEnabled.value
          : this.onlineBookingEnabled,
      onlineBookingPrice: data.onlineBookingPrice.present
          ? data.onlineBookingPrice.value
          : this.onlineBookingPrice,
      paymentAccountName: data.paymentAccountName.present
          ? data.paymentAccountName.value
          : this.paymentAccountName,
      paymentAccountPhone: data.paymentAccountPhone.present
          ? data.paymentAccountPhone.value
          : this.paymentAccountPhone,
      paymentQrImage: data.paymentQrImage.present
          ? data.paymentQrImage.value
          : this.paymentQrImage,
      paymentInstructions: data.paymentInstructions.present
          ? data.paymentInstructions.value
          : this.paymentInstructions,
      subscriptionPlan: data.subscriptionPlan.present
          ? data.subscriptionPlan.value
          : this.subscriptionPlan,
      subscriptionMonths: data.subscriptionMonths.present
          ? data.subscriptionMonths.value
          : this.subscriptionMonths,
      subscriptionExpiresAt: data.subscriptionExpiresAt.present
          ? data.subscriptionExpiresAt.value
          : this.subscriptionExpiresAt,
      accessMode: data.accessMode.present
          ? data.accessMode.value
          : this.accessMode,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinUpdatedAt: $pinUpdatedAt, ')
          ..write('recoveryCodeHash: $recoveryCodeHash, ')
          ..write('recoveryCodeSalt: $recoveryCodeSalt, ')
          ..write('recoveryCodeCreatedAt: $recoveryCodeCreatedAt, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('lockUntil: $lockUntil, ')
          ..write('currency: $currency, ')
          ..write('slotMinutes: $slotMinutes, ')
          ..write('defaultPrice: $defaultPrice, ')
          ..write('language: $language, ')
          ..write('themeMode: $themeMode, ')
          ..write('ownerPhone: $ownerPhone, ')
          ..write('accountPhone: $accountPhone, ')
          ..write('ownerName: $ownerName, ')
          ..write('fieldName: $fieldName, ')
          ..write('publicId: $publicId, ')
          ..write('onlineBookingEnabled: $onlineBookingEnabled, ')
          ..write('onlineBookingPrice: $onlineBookingPrice, ')
          ..write('paymentAccountName: $paymentAccountName, ')
          ..write('paymentAccountPhone: $paymentAccountPhone, ')
          ..write('paymentQrImage: $paymentQrImage, ')
          ..write('paymentInstructions: $paymentInstructions, ')
          ..write('subscriptionPlan: $subscriptionPlan, ')
          ..write('subscriptionMonths: $subscriptionMonths, ')
          ..write('subscriptionExpiresAt: $subscriptionExpiresAt, ')
          ..write('accessMode: $accessMode, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    pinHash,
    pinSalt,
    pinUpdatedAt,
    recoveryCodeHash,
    recoveryCodeSalt,
    recoveryCodeCreatedAt,
    biometricEnabled,
    failedAttempts,
    lockUntil,
    currency,
    slotMinutes,
    defaultPrice,
    language,
    themeMode,
    ownerPhone,
    accountPhone,
    ownerName,
    fieldName,
    publicId,
    onlineBookingEnabled,
    onlineBookingPrice,
    paymentAccountName,
    paymentAccountPhone,
    paymentQrImage,
    paymentInstructions,
    subscriptionPlan,
    subscriptionMonths,
    subscriptionExpiresAt,
    accessMode,
    schemaVersion,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.pinUpdatedAt == this.pinUpdatedAt &&
          other.recoveryCodeHash == this.recoveryCodeHash &&
          other.recoveryCodeSalt == this.recoveryCodeSalt &&
          other.recoveryCodeCreatedAt == this.recoveryCodeCreatedAt &&
          other.biometricEnabled == this.biometricEnabled &&
          other.failedAttempts == this.failedAttempts &&
          other.lockUntil == this.lockUntil &&
          other.currency == this.currency &&
          other.slotMinutes == this.slotMinutes &&
          other.defaultPrice == this.defaultPrice &&
          other.language == this.language &&
          other.themeMode == this.themeMode &&
          other.ownerPhone == this.ownerPhone &&
          other.accountPhone == this.accountPhone &&
          other.ownerName == this.ownerName &&
          other.fieldName == this.fieldName &&
          other.publicId == this.publicId &&
          other.onlineBookingEnabled == this.onlineBookingEnabled &&
          other.onlineBookingPrice == this.onlineBookingPrice &&
          other.paymentAccountName == this.paymentAccountName &&
          other.paymentAccountPhone == this.paymentAccountPhone &&
          other.paymentQrImage == this.paymentQrImage &&
          other.paymentInstructions == this.paymentInstructions &&
          other.subscriptionPlan == this.subscriptionPlan &&
          other.subscriptionMonths == this.subscriptionMonths &&
          other.subscriptionExpiresAt == this.subscriptionExpiresAt &&
          other.accessMode == this.accessMode &&
          other.schemaVersion == this.schemaVersion &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> id;
  final Value<String?> pinHash;
  final Value<String?> pinSalt;
  final Value<DateTime?> pinUpdatedAt;
  final Value<String?> recoveryCodeHash;
  final Value<String?> recoveryCodeSalt;
  final Value<DateTime?> recoveryCodeCreatedAt;
  final Value<bool> biometricEnabled;
  final Value<int> failedAttempts;
  final Value<DateTime?> lockUntil;
  final Value<String> currency;
  final Value<int> slotMinutes;
  final Value<int?> defaultPrice;
  final Value<String> language;
  final Value<String> themeMode;
  final Value<String?> ownerPhone;
  final Value<String?> accountPhone;
  final Value<String?> ownerName;
  final Value<String?> fieldName;
  final Value<String?> publicId;
  final Value<bool> onlineBookingEnabled;
  final Value<int?> onlineBookingPrice;
  final Value<String?> paymentAccountName;
  final Value<String?> paymentAccountPhone;
  final Value<String?> paymentQrImage;
  final Value<String?> paymentInstructions;
  final Value<String?> subscriptionPlan;
  final Value<int?> subscriptionMonths;
  final Value<DateTime?> subscriptionExpiresAt;
  final Value<String?> accessMode;
  final Value<int> schemaVersion;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.pinUpdatedAt = const Value.absent(),
    this.recoveryCodeHash = const Value.absent(),
    this.recoveryCodeSalt = const Value.absent(),
    this.recoveryCodeCreatedAt = const Value.absent(),
    this.biometricEnabled = const Value.absent(),
    this.failedAttempts = const Value.absent(),
    this.lockUntil = const Value.absent(),
    this.currency = const Value.absent(),
    this.slotMinutes = const Value.absent(),
    this.defaultPrice = const Value.absent(),
    this.language = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.ownerPhone = const Value.absent(),
    this.accountPhone = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.publicId = const Value.absent(),
    this.onlineBookingEnabled = const Value.absent(),
    this.onlineBookingPrice = const Value.absent(),
    this.paymentAccountName = const Value.absent(),
    this.paymentAccountPhone = const Value.absent(),
    this.paymentQrImage = const Value.absent(),
    this.paymentInstructions = const Value.absent(),
    this.subscriptionPlan = const Value.absent(),
    this.subscriptionMonths = const Value.absent(),
    this.subscriptionExpiresAt = const Value.absent(),
    this.accessMode = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.pinUpdatedAt = const Value.absent(),
    this.recoveryCodeHash = const Value.absent(),
    this.recoveryCodeSalt = const Value.absent(),
    this.recoveryCodeCreatedAt = const Value.absent(),
    this.biometricEnabled = const Value.absent(),
    this.failedAttempts = const Value.absent(),
    this.lockUntil = const Value.absent(),
    this.currency = const Value.absent(),
    this.slotMinutes = const Value.absent(),
    this.defaultPrice = const Value.absent(),
    this.language = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.ownerPhone = const Value.absent(),
    this.accountPhone = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.publicId = const Value.absent(),
    this.onlineBookingEnabled = const Value.absent(),
    this.onlineBookingPrice = const Value.absent(),
    this.paymentAccountName = const Value.absent(),
    this.paymentAccountPhone = const Value.absent(),
    this.paymentQrImage = const Value.absent(),
    this.paymentInstructions = const Value.absent(),
    this.subscriptionPlan = const Value.absent(),
    this.subscriptionMonths = const Value.absent(),
    this.subscriptionExpiresAt = const Value.absent(),
    this.accessMode = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt);
  static Insertable<AppSetting> custom({
    Expression<String>? id,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<DateTime>? pinUpdatedAt,
    Expression<String>? recoveryCodeHash,
    Expression<String>? recoveryCodeSalt,
    Expression<DateTime>? recoveryCodeCreatedAt,
    Expression<bool>? biometricEnabled,
    Expression<int>? failedAttempts,
    Expression<DateTime>? lockUntil,
    Expression<String>? currency,
    Expression<int>? slotMinutes,
    Expression<int>? defaultPrice,
    Expression<String>? language,
    Expression<String>? themeMode,
    Expression<String>? ownerPhone,
    Expression<String>? accountPhone,
    Expression<String>? ownerName,
    Expression<String>? fieldName,
    Expression<String>? publicId,
    Expression<bool>? onlineBookingEnabled,
    Expression<int>? onlineBookingPrice,
    Expression<String>? paymentAccountName,
    Expression<String>? paymentAccountPhone,
    Expression<String>? paymentQrImage,
    Expression<String>? paymentInstructions,
    Expression<String>? subscriptionPlan,
    Expression<int>? subscriptionMonths,
    Expression<DateTime>? subscriptionExpiresAt,
    Expression<String>? accessMode,
    Expression<int>? schemaVersion,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (pinUpdatedAt != null) 'pin_updated_at': pinUpdatedAt,
      if (recoveryCodeHash != null) 'recovery_code_hash': recoveryCodeHash,
      if (recoveryCodeSalt != null) 'recovery_code_salt': recoveryCodeSalt,
      if (recoveryCodeCreatedAt != null)
        'recovery_code_created_at': recoveryCodeCreatedAt,
      if (biometricEnabled != null) 'biometric_enabled': biometricEnabled,
      if (failedAttempts != null) 'failed_attempts': failedAttempts,
      if (lockUntil != null) 'lock_until': lockUntil,
      if (currency != null) 'currency': currency,
      if (slotMinutes != null) 'slot_minutes': slotMinutes,
      if (defaultPrice != null) 'default_price': defaultPrice,
      if (language != null) 'language': language,
      if (themeMode != null) 'theme_mode': themeMode,
      if (ownerPhone != null) 'owner_phone': ownerPhone,
      if (accountPhone != null) 'account_phone': accountPhone,
      if (ownerName != null) 'owner_name': ownerName,
      if (fieldName != null) 'field_name': fieldName,
      if (publicId != null) 'public_id': publicId,
      if (onlineBookingEnabled != null)
        'online_booking_enabled': onlineBookingEnabled,
      if (onlineBookingPrice != null)
        'online_booking_price': onlineBookingPrice,
      if (paymentAccountName != null)
        'payment_account_name': paymentAccountName,
      if (paymentAccountPhone != null)
        'payment_account_phone': paymentAccountPhone,
      if (paymentQrImage != null) 'payment_qr_image': paymentQrImage,
      if (paymentInstructions != null)
        'payment_instructions': paymentInstructions,
      if (subscriptionPlan != null) 'subscription_plan': subscriptionPlan,
      if (subscriptionMonths != null) 'subscription_months': subscriptionMonths,
      if (subscriptionExpiresAt != null)
        'subscription_expires_at': subscriptionExpiresAt,
      if (accessMode != null) 'access_mode': accessMode,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? id,
    Value<String?>? pinHash,
    Value<String?>? pinSalt,
    Value<DateTime?>? pinUpdatedAt,
    Value<String?>? recoveryCodeHash,
    Value<String?>? recoveryCodeSalt,
    Value<DateTime?>? recoveryCodeCreatedAt,
    Value<bool>? biometricEnabled,
    Value<int>? failedAttempts,
    Value<DateTime?>? lockUntil,
    Value<String>? currency,
    Value<int>? slotMinutes,
    Value<int?>? defaultPrice,
    Value<String>? language,
    Value<String>? themeMode,
    Value<String?>? ownerPhone,
    Value<String?>? accountPhone,
    Value<String?>? ownerName,
    Value<String?>? fieldName,
    Value<String?>? publicId,
    Value<bool>? onlineBookingEnabled,
    Value<int?>? onlineBookingPrice,
    Value<String?>? paymentAccountName,
    Value<String?>? paymentAccountPhone,
    Value<String?>? paymentQrImage,
    Value<String?>? paymentInstructions,
    Value<String?>? subscriptionPlan,
    Value<int?>? subscriptionMonths,
    Value<DateTime?>? subscriptionExpiresAt,
    Value<String?>? accessMode,
    Value<int>? schemaVersion,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      pinUpdatedAt: pinUpdatedAt ?? this.pinUpdatedAt,
      recoveryCodeHash: recoveryCodeHash ?? this.recoveryCodeHash,
      recoveryCodeSalt: recoveryCodeSalt ?? this.recoveryCodeSalt,
      recoveryCodeCreatedAt:
          recoveryCodeCreatedAt ?? this.recoveryCodeCreatedAt,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockUntil: lockUntil ?? this.lockUntil,
      currency: currency ?? this.currency,
      slotMinutes: slotMinutes ?? this.slotMinutes,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      accountPhone: accountPhone ?? this.accountPhone,
      ownerName: ownerName ?? this.ownerName,
      fieldName: fieldName ?? this.fieldName,
      publicId: publicId ?? this.publicId,
      onlineBookingEnabled: onlineBookingEnabled ?? this.onlineBookingEnabled,
      onlineBookingPrice: onlineBookingPrice ?? this.onlineBookingPrice,
      paymentAccountName: paymentAccountName ?? this.paymentAccountName,
      paymentAccountPhone: paymentAccountPhone ?? this.paymentAccountPhone,
      paymentQrImage: paymentQrImage ?? this.paymentQrImage,
      paymentInstructions: paymentInstructions ?? this.paymentInstructions,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionMonths: subscriptionMonths ?? this.subscriptionMonths,
      subscriptionExpiresAt:
          subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      accessMode: accessMode ?? this.accessMode,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (pinUpdatedAt.present) {
      map['pin_updated_at'] = Variable<DateTime>(pinUpdatedAt.value);
    }
    if (recoveryCodeHash.present) {
      map['recovery_code_hash'] = Variable<String>(recoveryCodeHash.value);
    }
    if (recoveryCodeSalt.present) {
      map['recovery_code_salt'] = Variable<String>(recoveryCodeSalt.value);
    }
    if (recoveryCodeCreatedAt.present) {
      map['recovery_code_created_at'] = Variable<DateTime>(
        recoveryCodeCreatedAt.value,
      );
    }
    if (biometricEnabled.present) {
      map['biometric_enabled'] = Variable<bool>(biometricEnabled.value);
    }
    if (failedAttempts.present) {
      map['failed_attempts'] = Variable<int>(failedAttempts.value);
    }
    if (lockUntil.present) {
      map['lock_until'] = Variable<DateTime>(lockUntil.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (slotMinutes.present) {
      map['slot_minutes'] = Variable<int>(slotMinutes.value);
    }
    if (defaultPrice.present) {
      map['default_price'] = Variable<int>(defaultPrice.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (ownerPhone.present) {
      map['owner_phone'] = Variable<String>(ownerPhone.value);
    }
    if (accountPhone.present) {
      map['account_phone'] = Variable<String>(accountPhone.value);
    }
    if (ownerName.present) {
      map['owner_name'] = Variable<String>(ownerName.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (onlineBookingEnabled.present) {
      map['online_booking_enabled'] = Variable<bool>(
        onlineBookingEnabled.value,
      );
    }
    if (onlineBookingPrice.present) {
      map['online_booking_price'] = Variable<int>(onlineBookingPrice.value);
    }
    if (paymentAccountName.present) {
      map['payment_account_name'] = Variable<String>(paymentAccountName.value);
    }
    if (paymentAccountPhone.present) {
      map['payment_account_phone'] = Variable<String>(
        paymentAccountPhone.value,
      );
    }
    if (paymentQrImage.present) {
      map['payment_qr_image'] = Variable<String>(paymentQrImage.value);
    }
    if (paymentInstructions.present) {
      map['payment_instructions'] = Variable<String>(paymentInstructions.value);
    }
    if (subscriptionPlan.present) {
      map['subscription_plan'] = Variable<String>(subscriptionPlan.value);
    }
    if (subscriptionMonths.present) {
      map['subscription_months'] = Variable<int>(subscriptionMonths.value);
    }
    if (subscriptionExpiresAt.present) {
      map['subscription_expires_at'] = Variable<DateTime>(
        subscriptionExpiresAt.value,
      );
    }
    if (accessMode.present) {
      map['access_mode'] = Variable<String>(accessMode.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinUpdatedAt: $pinUpdatedAt, ')
          ..write('recoveryCodeHash: $recoveryCodeHash, ')
          ..write('recoveryCodeSalt: $recoveryCodeSalt, ')
          ..write('recoveryCodeCreatedAt: $recoveryCodeCreatedAt, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('lockUntil: $lockUntil, ')
          ..write('currency: $currency, ')
          ..write('slotMinutes: $slotMinutes, ')
          ..write('defaultPrice: $defaultPrice, ')
          ..write('language: $language, ')
          ..write('themeMode: $themeMode, ')
          ..write('ownerPhone: $ownerPhone, ')
          ..write('accountPhone: $accountPhone, ')
          ..write('ownerName: $ownerName, ')
          ..write('fieldName: $fieldName, ')
          ..write('publicId: $publicId, ')
          ..write('onlineBookingEnabled: $onlineBookingEnabled, ')
          ..write('onlineBookingPrice: $onlineBookingPrice, ')
          ..write('paymentAccountName: $paymentAccountName, ')
          ..write('paymentAccountPhone: $paymentAccountPhone, ')
          ..write('paymentQrImage: $paymentQrImage, ')
          ..write('paymentInstructions: $paymentInstructions, ')
          ..write('subscriptionPlan: $subscriptionPlan, ')
          ..write('subscriptionMonths: $subscriptionMonths, ')
          ..write('subscriptionExpiresAt: $subscriptionExpiresAt, ')
          ..write('accessMode: $accessMode, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sync-state'),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    lastSyncedAt,
    lastAttemptAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String id;
  final String deviceId;
  final DateTime? lastSyncedAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
  const SyncStateRow({
    required this.id,
    required this.deviceId,
    this.lastSyncedAt,
    this.lastAttemptAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<String>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncStateRow copyWith({
    String? id,
    String? deviceId,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => SyncStateRow(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncStateRow copyWithCompanion(SyncStatesCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deviceId, lastSyncedAt, lastAttemptAt, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastError == this.lastError);
}

class SyncStatesCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> id;
  final Value<String> deviceId;
  final Value<DateTime?> lastSyncedAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    this.lastSyncedAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId);
  static Insertable<SyncStateRow> custom({
    Expression<String>? id,
    Expression<String>? deviceId,
    Expression<DateTime>? lastSyncedAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? id,
    Value<String>? deviceId,
    Value<DateTime?>? lastSyncedAt,
    Value<DateTime?>? lastAttemptAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entity,
    entityId,
    op,
    payload,
    createdAt,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxEntry extends DataClass implements Insertable<SyncOutboxEntry> {
  final int id;
  final String entity;
  final String entityId;
  final String op;
  final String payload;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;
  const SyncOutboxEntry({
    required this.id,
    required this.entity,
    required this.entityId,
    required this.op,
    required this.payload,
    required this.createdAt,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entity: Value(entity),
      entityId: Value(entityId),
      op: Value(op),
      payload: Value(payload),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncOutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxEntry copyWith({
    int? id,
    String? entity,
    String? entityId,
    String? op,
    String? payload,
    DateTime? createdAt,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxEntry(
    id: id ?? this.id,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxEntry copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxEntry(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entity,
    entityId,
    op,
    payload,
    createdAt,
    attempts,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxEntry &&
          other.id == this.id &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxEntry> {
  final Value<int> id;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entity,
    required String entityId,
    required String op,
    required String payload,
    required DateTime createdAt,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : entity = Value(entity),
       entityId = Value(entityId),
       op = Value(op),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? attempts,
    Value<String?>? lastError,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BookingsTable bookings = $BookingsTable(this);
  late final $OnlineBookingsTable onlineBookings = $OnlineBookingsTable(this);
  late final $OnlineBookingNoticesTable onlineBookingNotices =
      $OnlineBookingNoticesTable(this);
  late final $OnlineBookingAlertsTable onlineBookingAlerts =
      $OnlineBookingAlertsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookings,
    onlineBookings,
    onlineBookingNotices,
    onlineBookingAlerts,
    expenses,
    expenseCategories,
    settings,
    syncStates,
    syncOutbox,
  ];
}

typedef $$BookingsTableCreateCompanionBuilder = BookingsCompanion Function({
  required String id,
  required String teamName,
  Value<String?> phone,
  required String date,
  required String startTime,
  Value<int> durationMinutes,
  required String endTime,
  required int price,
  Value<int?> deposit,
  Value<bool?> depositRefunded,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<DateTime?> cancelledAt,
  Value<String?> note,
  Value<String> source,
  Value<String> paymentStatus,
  Value<int> paidAmount,
  Value<String?> cancelledBy,
  Value<String?> onlineBookingId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String> syncStatus,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$BookingsTableUpdateCompanionBuilder = BookingsCompanion Function({
  Value<String> id,
  Value<String> teamName,
  Value<String?> phone,
  Value<String> date,
  Value<String> startTime,
  Value<int> durationMinutes,
  Value<String> endTime,
  Value<int> price,
  Value<int?> deposit,
  Value<bool?> depositRefunded,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<DateTime?> cancelledAt,
  Value<String?> note,
  Value<String> source,
  Value<String> paymentStatus,
  Value<int> paidAmount,
  Value<String?> cancelledBy,
  Value<String?> onlineBookingId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> syncStatus,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$BookingsTableFilterComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deposit => $composableBuilder(
    column: $table.deposit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get depositRefunded => $composableBuilder(
    column: $table.depositRefunded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onlineBookingId => $composableBuilder(
    column: $table.onlineBookingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deposit => $composableBuilder(
    column: $table.deposit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get depositRefunded => $composableBuilder(
    column: $table.depositRefunded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onlineBookingId => $composableBuilder(
    column: $table.onlineBookingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get teamName =>
      $composableBuilder(column: $table.teamName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get deposit =>
      $composableBuilder(column: $table.deposit, builder: (column) => column);

  GeneratedColumn<bool> get depositRefunded => $composableBuilder(
    column: $table.depositRefunded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get onlineBookingId => $composableBuilder(
    column: $table.onlineBookingId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$BookingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookingsTable,
          BookingRow,
          $$BookingsTableFilterComposer,
          $$BookingsTableOrderingComposer,
          $$BookingsTableAnnotationComposer,
          $$BookingsTableCreateCompanionBuilder,
          $$BookingsTableUpdateCompanionBuilder,
          (
            BookingRow,
            BaseReferences<_$AppDatabase, $BookingsTable, BookingRow>,
          ),
          BookingRow,
          PrefetchHooks Function()
        > {
  $$BookingsTableTableManager(_$AppDatabase db, $BookingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> teamName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> startTime = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> endTime = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<int?> deposit = const Value.absent(),
                Value<bool?> depositRefunded = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> paymentStatus = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<String?> cancelledBy = const Value.absent(),
                Value<String?> onlineBookingId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion(
                id: id,
                teamName: teamName,
                phone: phone,
                date: date,
                startTime: startTime,
                durationMinutes: durationMinutes,
                endTime: endTime,
                price: price,
                deposit: deposit,
                depositRefunded: depositRefunded,
                status: status,
                completedAt: completedAt,
                cancelledAt: cancelledAt,
                note: note,
                source: source,
                paymentStatus: paymentStatus,
                paidAmount: paidAmount,
                cancelledBy: cancelledBy,
                onlineBookingId: onlineBookingId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String teamName,
                Value<String?> phone = const Value.absent(),
                required String date,
                required String startTime,
                Value<int> durationMinutes = const Value.absent(),
                required String endTime,
                required int price,
                Value<int?> deposit = const Value.absent(),
                Value<bool?> depositRefunded = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> paymentStatus = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<String?> cancelledBy = const Value.absent(),
                Value<String?> onlineBookingId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion.insert(
                id: id,
                teamName: teamName,
                phone: phone,
                date: date,
                startTime: startTime,
                durationMinutes: durationMinutes,
                endTime: endTime,
                price: price,
                deposit: deposit,
                depositRefunded: depositRefunded,
                status: status,
                completedAt: completedAt,
                cancelledAt: cancelledAt,
                note: note,
                source: source,
                paymentStatus: paymentStatus,
                paidAmount: paidAmount,
                cancelledBy: cancelledBy,
                onlineBookingId: onlineBookingId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookingsTable, BookingRow>(table),
                  BaseReferences<_$AppDatabase, $BookingsTable, BookingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookingsTable,
      BookingRow,
      $$BookingsTableFilterComposer,
      $$BookingsTableOrderingComposer,
      $$BookingsTableAnnotationComposer,
      $$BookingsTableCreateCompanionBuilder,
      $$BookingsTableUpdateCompanionBuilder,
      (BookingRow, BaseReferences<_$AppDatabase, $BookingsTable, BookingRow>),
      BookingRow,
      PrefetchHooks Function()
    >;
typedef $$OnlineBookingsTableCreateCompanionBuilder =
    OnlineBookingsCompanion Function({
      required String id,
      required String teamName,
      required String phone,
      required String date,
      required String startTime,
      Value<int> durationMinutes,
      required String endTime,
      required int price,
      Value<String> status,
      required DateTime holdExpiresAt,
      Value<String?> paymentJson,
      Value<String?> reviewNote,
      Value<DateTime?> reviewedAt,
      Value<String?> bookingId,
      Value<DateTime?> cancelledAt,
      Value<String?> cancelledBy,
      Value<bool> noRefund,
      Value<String?> noRefundNotice,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OnlineBookingsTableUpdateCompanionBuilder =
    OnlineBookingsCompanion Function({
      Value<String> id,
      Value<String> teamName,
      Value<String> phone,
      Value<String> date,
      Value<String> startTime,
      Value<int> durationMinutes,
      Value<String> endTime,
      Value<int> price,
      Value<String> status,
      Value<DateTime> holdExpiresAt,
      Value<String?> paymentJson,
      Value<String?> reviewNote,
      Value<DateTime?> reviewedAt,
      Value<String?> bookingId,
      Value<DateTime?> cancelledAt,
      Value<String?> cancelledBy,
      Value<bool> noRefund,
      Value<String?> noRefundNotice,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$OnlineBookingsTableFilterComposer
    extends Composer<_$AppDatabase, $OnlineBookingsTable> {
  $$OnlineBookingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get holdExpiresAt => $composableBuilder(
    column: $table.holdExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookingId => $composableBuilder(
    column: $table.bookingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get noRefund => $composableBuilder(
    column: $table.noRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noRefundNotice => $composableBuilder(
    column: $table.noRefundNotice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OnlineBookingsTableOrderingComposer
    extends Composer<_$AppDatabase, $OnlineBookingsTable> {
  $$OnlineBookingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get holdExpiresAt => $composableBuilder(
    column: $table.holdExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookingId => $composableBuilder(
    column: $table.bookingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get noRefund => $composableBuilder(
    column: $table.noRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noRefundNotice => $composableBuilder(
    column: $table.noRefundNotice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OnlineBookingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnlineBookingsTable> {
  $$OnlineBookingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get teamName =>
      $composableBuilder(column: $table.teamName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get holdExpiresAt => $composableBuilder(
    column: $table.holdExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookingId =>
      $composableBuilder(column: $table.bookingId, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancelledBy => $composableBuilder(
    column: $table.cancelledBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get noRefund =>
      $composableBuilder(column: $table.noRefund, builder: (column) => column);

  GeneratedColumn<String> get noRefundNotice => $composableBuilder(
    column: $table.noRefundNotice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OnlineBookingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OnlineBookingsTable,
          OnlineBookingRow,
          $$OnlineBookingsTableFilterComposer,
          $$OnlineBookingsTableOrderingComposer,
          $$OnlineBookingsTableAnnotationComposer,
          $$OnlineBookingsTableCreateCompanionBuilder,
          $$OnlineBookingsTableUpdateCompanionBuilder,
          (
            OnlineBookingRow,
            BaseReferences<
              _$AppDatabase,
              $OnlineBookingsTable,
              OnlineBookingRow
            >,
          ),
          OnlineBookingRow,
          PrefetchHooks Function()
        > {
  $$OnlineBookingsTableTableManager(
    _$AppDatabase db,
    $OnlineBookingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnlineBookingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnlineBookingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OnlineBookingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> teamName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> startTime = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> endTime = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> holdExpiresAt = const Value.absent(),
                Value<String?> paymentJson = const Value.absent(),
                Value<String?> reviewNote = const Value.absent(),
                Value<DateTime?> reviewedAt = const Value.absent(),
                Value<String?> bookingId = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<String?> cancelledBy = const Value.absent(),
                Value<bool> noRefund = const Value.absent(),
                Value<String?> noRefundNotice = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingsCompanion(
                id: id,
                teamName: teamName,
                phone: phone,
                date: date,
                startTime: startTime,
                durationMinutes: durationMinutes,
                endTime: endTime,
                price: price,
                status: status,
                holdExpiresAt: holdExpiresAt,
                paymentJson: paymentJson,
                reviewNote: reviewNote,
                reviewedAt: reviewedAt,
                bookingId: bookingId,
                cancelledAt: cancelledAt,
                cancelledBy: cancelledBy,
                noRefund: noRefund,
                noRefundNotice: noRefundNotice,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String teamName,
                required String phone,
                required String date,
                required String startTime,
                Value<int> durationMinutes = const Value.absent(),
                required String endTime,
                required int price,
                Value<String> status = const Value.absent(),
                required DateTime holdExpiresAt,
                Value<String?> paymentJson = const Value.absent(),
                Value<String?> reviewNote = const Value.absent(),
                Value<DateTime?> reviewedAt = const Value.absent(),
                Value<String?> bookingId = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<String?> cancelledBy = const Value.absent(),
                Value<bool> noRefund = const Value.absent(),
                Value<String?> noRefundNotice = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingsCompanion.insert(
                id: id,
                teamName: teamName,
                phone: phone,
                date: date,
                startTime: startTime,
                durationMinutes: durationMinutes,
                endTime: endTime,
                price: price,
                status: status,
                holdExpiresAt: holdExpiresAt,
                paymentJson: paymentJson,
                reviewNote: reviewNote,
                reviewedAt: reviewedAt,
                bookingId: bookingId,
                cancelledAt: cancelledAt,
                cancelledBy: cancelledBy,
                noRefund: noRefund,
                noRefundNotice: noRefundNotice,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OnlineBookingsTable, OnlineBookingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OnlineBookingsTable,
                    OnlineBookingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnlineBookingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OnlineBookingsTable,
      OnlineBookingRow,
      $$OnlineBookingsTableFilterComposer,
      $$OnlineBookingsTableOrderingComposer,
      $$OnlineBookingsTableAnnotationComposer,
      $$OnlineBookingsTableCreateCompanionBuilder,
      $$OnlineBookingsTableUpdateCompanionBuilder,
      (
        OnlineBookingRow,
        BaseReferences<_$AppDatabase, $OnlineBookingsTable, OnlineBookingRow>,
      ),
      OnlineBookingRow,
      PrefetchHooks Function()
    >;
typedef $$OnlineBookingNoticesTableCreateCompanionBuilder =
    OnlineBookingNoticesCompanion Function({
      required String id,
      required String teamName,
      required String date,
      required String startTime,
      required String endTime,
      Value<String?> deleteReason,
      required DateTime deletedAt,
      Value<DateTime?> dismissedAt,
      Value<int> rowid,
    });
typedef $$OnlineBookingNoticesTableUpdateCompanionBuilder =
    OnlineBookingNoticesCompanion Function({
      Value<String> id,
      Value<String> teamName,
      Value<String> date,
      Value<String> startTime,
      Value<String> endTime,
      Value<String?> deleteReason,
      Value<DateTime> deletedAt,
      Value<DateTime?> dismissedAt,
      Value<int> rowid,
    });

class $$OnlineBookingNoticesTableFilterComposer
    extends Composer<_$AppDatabase, $OnlineBookingNoticesTable> {
  $$OnlineBookingNoticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deleteReason => $composableBuilder(
    column: $table.deleteReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OnlineBookingNoticesTableOrderingComposer
    extends Composer<_$AppDatabase, $OnlineBookingNoticesTable> {
  $$OnlineBookingNoticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teamName => $composableBuilder(
    column: $table.teamName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deleteReason => $composableBuilder(
    column: $table.deleteReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OnlineBookingNoticesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnlineBookingNoticesTable> {
  $$OnlineBookingNoticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get teamName =>
      $composableBuilder(column: $table.teamName, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get deleteReason => $composableBuilder(
    column: $table.deleteReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );
}

class $$OnlineBookingNoticesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OnlineBookingNoticesTable,
          OnlineBookingNoticeRow,
          $$OnlineBookingNoticesTableFilterComposer,
          $$OnlineBookingNoticesTableOrderingComposer,
          $$OnlineBookingNoticesTableAnnotationComposer,
          $$OnlineBookingNoticesTableCreateCompanionBuilder,
          $$OnlineBookingNoticesTableUpdateCompanionBuilder,
          (
            OnlineBookingNoticeRow,
            BaseReferences<
              _$AppDatabase,
              $OnlineBookingNoticesTable,
              OnlineBookingNoticeRow
            >,
          ),
          OnlineBookingNoticeRow,
          PrefetchHooks Function()
        > {
  $$OnlineBookingNoticesTableTableManager(
    _$AppDatabase db,
    $OnlineBookingNoticesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnlineBookingNoticesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnlineBookingNoticesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OnlineBookingNoticesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> teamName = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> startTime = const Value.absent(),
                Value<String> endTime = const Value.absent(),
                Value<String?> deleteReason = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingNoticesCompanion(
                id: id,
                teamName: teamName,
                date: date,
                startTime: startTime,
                endTime: endTime,
                deleteReason: deleteReason,
                deletedAt: deletedAt,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String teamName,
                required String date,
                required String startTime,
                required String endTime,
                Value<String?> deleteReason = const Value.absent(),
                required DateTime deletedAt,
                Value<DateTime?> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingNoticesCompanion.insert(
                id: id,
                teamName: teamName,
                date: date,
                startTime: startTime,
                endTime: endTime,
                deleteReason: deleteReason,
                deletedAt: deletedAt,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $OnlineBookingNoticesTable,
                    OnlineBookingNoticeRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OnlineBookingNoticesTable,
                    OnlineBookingNoticeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnlineBookingNoticesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OnlineBookingNoticesTable,
      OnlineBookingNoticeRow,
      $$OnlineBookingNoticesTableFilterComposer,
      $$OnlineBookingNoticesTableOrderingComposer,
      $$OnlineBookingNoticesTableAnnotationComposer,
      $$OnlineBookingNoticesTableCreateCompanionBuilder,
      $$OnlineBookingNoticesTableUpdateCompanionBuilder,
      (
        OnlineBookingNoticeRow,
        BaseReferences<
          _$AppDatabase,
          $OnlineBookingNoticesTable,
          OnlineBookingNoticeRow
        >,
      ),
      OnlineBookingNoticeRow,
      PrefetchHooks Function()
    >;
typedef $$OnlineBookingAlertsTableCreateCompanionBuilder =
    OnlineBookingAlertsCompanion Function({
      required String bookingId,
      required DateTime notifiedAt,
      Value<int> rowid,
    });
typedef $$OnlineBookingAlertsTableUpdateCompanionBuilder =
    OnlineBookingAlertsCompanion Function({
      Value<String> bookingId,
      Value<DateTime> notifiedAt,
      Value<int> rowid,
    });

class $$OnlineBookingAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $OnlineBookingAlertsTable> {
  $$OnlineBookingAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookingId => $composableBuilder(
    column: $table.bookingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OnlineBookingAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $OnlineBookingAlertsTable> {
  $$OnlineBookingAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookingId => $composableBuilder(
    column: $table.bookingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OnlineBookingAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnlineBookingAlertsTable> {
  $$OnlineBookingAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookingId =>
      $composableBuilder(column: $table.bookingId, builder: (column) => column);

  GeneratedColumn<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => column,
  );
}

class $$OnlineBookingAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OnlineBookingAlertsTable,
          OnlineBookingAlertRow,
          $$OnlineBookingAlertsTableFilterComposer,
          $$OnlineBookingAlertsTableOrderingComposer,
          $$OnlineBookingAlertsTableAnnotationComposer,
          $$OnlineBookingAlertsTableCreateCompanionBuilder,
          $$OnlineBookingAlertsTableUpdateCompanionBuilder,
          (
            OnlineBookingAlertRow,
            BaseReferences<
              _$AppDatabase,
              $OnlineBookingAlertsTable,
              OnlineBookingAlertRow
            >,
          ),
          OnlineBookingAlertRow,
          PrefetchHooks Function()
        > {
  $$OnlineBookingAlertsTableTableManager(
    _$AppDatabase db,
    $OnlineBookingAlertsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnlineBookingAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnlineBookingAlertsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OnlineBookingAlertsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookingId = const Value.absent(),
                Value<DateTime> notifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingAlertsCompanion(
                bookingId: bookingId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookingId,
                required DateTime notifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => OnlineBookingAlertsCompanion.insert(
                bookingId: bookingId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OnlineBookingAlertsTable, OnlineBookingAlertRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $OnlineBookingAlertsTable,
                    OnlineBookingAlertRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnlineBookingAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OnlineBookingAlertsTable,
      OnlineBookingAlertRow,
      $$OnlineBookingAlertsTableFilterComposer,
      $$OnlineBookingAlertsTableOrderingComposer,
      $$OnlineBookingAlertsTableAnnotationComposer,
      $$OnlineBookingAlertsTableCreateCompanionBuilder,
      $$OnlineBookingAlertsTableUpdateCompanionBuilder,
      (
        OnlineBookingAlertRow,
        BaseReferences<
          _$AppDatabase,
          $OnlineBookingAlertsTable,
          OnlineBookingAlertRow
        >,
      ),
      OnlineBookingAlertRow,
      PrefetchHooks Function()
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required String date,
  required String category,
  required int amount,
  Value<String?> note,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String> syncStatus,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<String> category,
  Value<int> amount,
  Value<String?> note,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> syncStatus,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          ExpenseRow,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                date: date,
                category: category,
                amount: amount,
                note: note,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required String category,
                required int amount,
                Value<String?> note = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                date: date,
                category: category,
                amount: amount,
                note: note,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, ExpenseRow>(table),
                  BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      ExpenseRow,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseRow, BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      required String id,
      required String name,
      Value<DateTime?> deletedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime?> deletedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (
            ExpenseCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $ExpenseCategoriesTable,
              ExpenseCategoryRow
            >,
          ),
          ExpenseCategoryRow,
          PrefetchHooks Function()
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                id: id,
                name: name,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                id: id,
                name: name,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategoryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpenseCategoriesTable,
                    ExpenseCategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategoryRow,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (
        ExpenseCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow
        >,
      ),
      ExpenseCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<String> id,
  Value<String?> pinHash,
  Value<String?> pinSalt,
  Value<DateTime?> pinUpdatedAt,
  Value<String?> recoveryCodeHash,
  Value<String?> recoveryCodeSalt,
  Value<DateTime?> recoveryCodeCreatedAt,
  Value<bool> biometricEnabled,
  Value<int> failedAttempts,
  Value<DateTime?> lockUntil,
  Value<String> currency,
  Value<int> slotMinutes,
  Value<int?> defaultPrice,
  Value<String> language,
  Value<String> themeMode,
  Value<String?> ownerPhone,
  Value<String?> accountPhone,
  Value<String?> ownerName,
  Value<String?> fieldName,
  Value<String?> publicId,
  Value<bool> onlineBookingEnabled,
  Value<int?> onlineBookingPrice,
  Value<String?> paymentAccountName,
  Value<String?> paymentAccountPhone,
  Value<String?> paymentQrImage,
  Value<String?> paymentInstructions,
  Value<String?> subscriptionPlan,
  Value<int?> subscriptionMonths,
  Value<DateTime?> subscriptionExpiresAt,
  Value<String?> accessMode,
  Value<int> schemaVersion,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> id,
  Value<String?> pinHash,
  Value<String?> pinSalt,
  Value<DateTime?> pinUpdatedAt,
  Value<String?> recoveryCodeHash,
  Value<String?> recoveryCodeSalt,
  Value<DateTime?> recoveryCodeCreatedAt,
  Value<bool> biometricEnabled,
  Value<int> failedAttempts,
  Value<DateTime?> lockUntil,
  Value<String> currency,
  Value<int> slotMinutes,
  Value<int?> defaultPrice,
  Value<String> language,
  Value<String> themeMode,
  Value<String?> ownerPhone,
  Value<String?> accountPhone,
  Value<String?> ownerName,
  Value<String?> fieldName,
  Value<String?> publicId,
  Value<bool> onlineBookingEnabled,
  Value<int?> onlineBookingPrice,
  Value<String?> paymentAccountName,
  Value<String?> paymentAccountPhone,
  Value<String?> paymentQrImage,
  Value<String?> paymentInstructions,
  Value<String?> subscriptionPlan,
  Value<int?> subscriptionMonths,
  Value<DateTime?> subscriptionExpiresAt,
  Value<String?> accessMode,
  Value<int> schemaVersion,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pinUpdatedAt => $composableBuilder(
    column: $table.pinUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recoveryCodeHash => $composableBuilder(
    column: $table.recoveryCodeHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recoveryCodeSalt => $composableBuilder(
    column: $table.recoveryCodeSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recoveryCodeCreatedAt => $composableBuilder(
    column: $table.recoveryCodeCreatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lockUntil => $composableBuilder(
    column: $table.lockUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slotMinutes => $composableBuilder(
    column: $table.slotMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultPrice => $composableBuilder(
    column: $table.defaultPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerPhone => $composableBuilder(
    column: $table.ownerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountPhone => $composableBuilder(
    column: $table.accountPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicId => $composableBuilder(
    column: $table.publicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onlineBookingEnabled => $composableBuilder(
    column: $table.onlineBookingEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onlineBookingPrice => $composableBuilder(
    column: $table.onlineBookingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentAccountName => $composableBuilder(
    column: $table.paymentAccountName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentAccountPhone => $composableBuilder(
    column: $table.paymentAccountPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentQrImage => $composableBuilder(
    column: $table.paymentQrImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentInstructions => $composableBuilder(
    column: $table.paymentInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subscriptionMonths => $composableBuilder(
    column: $table.subscriptionMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get subscriptionExpiresAt => $composableBuilder(
    column: $table.subscriptionExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessMode => $composableBuilder(
    column: $table.accessMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pinUpdatedAt => $composableBuilder(
    column: $table.pinUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recoveryCodeHash => $composableBuilder(
    column: $table.recoveryCodeHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recoveryCodeSalt => $composableBuilder(
    column: $table.recoveryCodeSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recoveryCodeCreatedAt => $composableBuilder(
    column: $table.recoveryCodeCreatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lockUntil => $composableBuilder(
    column: $table.lockUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slotMinutes => $composableBuilder(
    column: $table.slotMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultPrice => $composableBuilder(
    column: $table.defaultPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerPhone => $composableBuilder(
    column: $table.ownerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountPhone => $composableBuilder(
    column: $table.accountPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicId => $composableBuilder(
    column: $table.publicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onlineBookingEnabled => $composableBuilder(
    column: $table.onlineBookingEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onlineBookingPrice => $composableBuilder(
    column: $table.onlineBookingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentAccountName => $composableBuilder(
    column: $table.paymentAccountName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentAccountPhone => $composableBuilder(
    column: $table.paymentAccountPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentQrImage => $composableBuilder(
    column: $table.paymentQrImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentInstructions => $composableBuilder(
    column: $table.paymentInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subscriptionMonths => $composableBuilder(
    column: $table.subscriptionMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get subscriptionExpiresAt => $composableBuilder(
    column: $table.subscriptionExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessMode => $composableBuilder(
    column: $table.accessMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<DateTime> get pinUpdatedAt => $composableBuilder(
    column: $table.pinUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recoveryCodeHash => $composableBuilder(
    column: $table.recoveryCodeHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recoveryCodeSalt => $composableBuilder(
    column: $table.recoveryCodeSalt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recoveryCodeCreatedAt => $composableBuilder(
    column: $table.recoveryCodeCreatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lockUntil =>
      $composableBuilder(column: $table.lockUntil, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get slotMinutes => $composableBuilder(
    column: $table.slotMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultPrice => $composableBuilder(
    column: $table.defaultPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get ownerPhone => $composableBuilder(
    column: $table.ownerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountPhone => $composableBuilder(
    column: $table.accountPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerName =>
      $composableBuilder(column: $table.ownerName, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumn<bool> get onlineBookingEnabled => $composableBuilder(
    column: $table.onlineBookingEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onlineBookingPrice => $composableBuilder(
    column: $table.onlineBookingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentAccountName => $composableBuilder(
    column: $table.paymentAccountName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentAccountPhone => $composableBuilder(
    column: $table.paymentAccountPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentQrImage => $composableBuilder(
    column: $table.paymentQrImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentInstructions => $composableBuilder(
    column: $table.paymentInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subscriptionPlan => $composableBuilder(
    column: $table.subscriptionPlan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subscriptionMonths => $composableBuilder(
    column: $table.subscriptionMonths,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get subscriptionExpiresAt => $composableBuilder(
    column: $table.subscriptionExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessMode => $composableBuilder(
    column: $table.accessMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          AppSetting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $SettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                Value<DateTime?> pinUpdatedAt = const Value.absent(),
                Value<String?> recoveryCodeHash = const Value.absent(),
                Value<String?> recoveryCodeSalt = const Value.absent(),
                Value<DateTime?> recoveryCodeCreatedAt = const Value.absent(),
                Value<bool> biometricEnabled = const Value.absent(),
                Value<int> failedAttempts = const Value.absent(),
                Value<DateTime?> lockUntil = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> slotMinutes = const Value.absent(),
                Value<int?> defaultPrice = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String?> ownerPhone = const Value.absent(),
                Value<String?> accountPhone = const Value.absent(),
                Value<String?> ownerName = const Value.absent(),
                Value<String?> fieldName = const Value.absent(),
                Value<String?> publicId = const Value.absent(),
                Value<bool> onlineBookingEnabled = const Value.absent(),
                Value<int?> onlineBookingPrice = const Value.absent(),
                Value<String?> paymentAccountName = const Value.absent(),
                Value<String?> paymentAccountPhone = const Value.absent(),
                Value<String?> paymentQrImage = const Value.absent(),
                Value<String?> paymentInstructions = const Value.absent(),
                Value<String?> subscriptionPlan = const Value.absent(),
                Value<int?> subscriptionMonths = const Value.absent(),
                Value<DateTime?> subscriptionExpiresAt = const Value.absent(),
                Value<String?> accessMode = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                pinUpdatedAt: pinUpdatedAt,
                recoveryCodeHash: recoveryCodeHash,
                recoveryCodeSalt: recoveryCodeSalt,
                recoveryCodeCreatedAt: recoveryCodeCreatedAt,
                biometricEnabled: biometricEnabled,
                failedAttempts: failedAttempts,
                lockUntil: lockUntil,
                currency: currency,
                slotMinutes: slotMinutes,
                defaultPrice: defaultPrice,
                language: language,
                themeMode: themeMode,
                ownerPhone: ownerPhone,
                accountPhone: accountPhone,
                ownerName: ownerName,
                fieldName: fieldName,
                publicId: publicId,
                onlineBookingEnabled: onlineBookingEnabled,
                onlineBookingPrice: onlineBookingPrice,
                paymentAccountName: paymentAccountName,
                paymentAccountPhone: paymentAccountPhone,
                paymentQrImage: paymentQrImage,
                paymentInstructions: paymentInstructions,
                subscriptionPlan: subscriptionPlan,
                subscriptionMonths: subscriptionMonths,
                subscriptionExpiresAt: subscriptionExpiresAt,
                accessMode: accessMode,
                schemaVersion: schemaVersion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<String?> pinSalt = const Value.absent(),
                Value<DateTime?> pinUpdatedAt = const Value.absent(),
                Value<String?> recoveryCodeHash = const Value.absent(),
                Value<String?> recoveryCodeSalt = const Value.absent(),
                Value<DateTime?> recoveryCodeCreatedAt = const Value.absent(),
                Value<bool> biometricEnabled = const Value.absent(),
                Value<int> failedAttempts = const Value.absent(),
                Value<DateTime?> lockUntil = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> slotMinutes = const Value.absent(),
                Value<int?> defaultPrice = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String?> ownerPhone = const Value.absent(),
                Value<String?> accountPhone = const Value.absent(),
                Value<String?> ownerName = const Value.absent(),
                Value<String?> fieldName = const Value.absent(),
                Value<String?> publicId = const Value.absent(),
                Value<bool> onlineBookingEnabled = const Value.absent(),
                Value<int?> onlineBookingPrice = const Value.absent(),
                Value<String?> paymentAccountName = const Value.absent(),
                Value<String?> paymentAccountPhone = const Value.absent(),
                Value<String?> paymentQrImage = const Value.absent(),
                Value<String?> paymentInstructions = const Value.absent(),
                Value<String?> subscriptionPlan = const Value.absent(),
                Value<int?> subscriptionMonths = const Value.absent(),
                Value<DateTime?> subscriptionExpiresAt = const Value.absent(),
                Value<String?> accessMode = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                pinUpdatedAt: pinUpdatedAt,
                recoveryCodeHash: recoveryCodeHash,
                recoveryCodeSalt: recoveryCodeSalt,
                recoveryCodeCreatedAt: recoveryCodeCreatedAt,
                biometricEnabled: biometricEnabled,
                failedAttempts: failedAttempts,
                lockUntil: lockUntil,
                currency: currency,
                slotMinutes: slotMinutes,
                defaultPrice: defaultPrice,
                language: language,
                themeMode: themeMode,
                ownerPhone: ownerPhone,
                accountPhone: accountPhone,
                ownerName: ownerName,
                fieldName: fieldName,
                publicId: publicId,
                onlineBookingEnabled: onlineBookingEnabled,
                onlineBookingPrice: onlineBookingPrice,
                paymentAccountName: paymentAccountName,
                paymentAccountPhone: paymentAccountPhone,
                paymentQrImage: paymentQrImage,
                paymentInstructions: paymentInstructions,
                subscriptionPlan: subscriptionPlan,
                subscriptionMonths: subscriptionMonths,
                subscriptionExpiresAt: subscriptionExpiresAt,
                accessMode: accessMode,
                schemaVersion: schemaVersion,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      AppSetting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (AppSetting, BaseReferences<_$AppDatabase, $SettingsTable, AppSetting>),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> id,
  required String deviceId,
  Value<DateTime?> lastSyncedAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> id,
  Value<String> deviceId,
  Value<DateTime?> lastSyncedAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncStateRow,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStatesTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                id: id,
                deviceId: deviceId,
                lastSyncedAt: lastSyncedAt,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String deviceId,
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                id: id,
                deviceId: deviceId,
                lastSyncedAt: lastSyncedAt,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStatesTable, SyncStateRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncStateRow,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStatesTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String entity,
  required String entityId,
  required String op,
  required String payload,
  required DateTime createdAt,
  Value<int> attempts,
  Value<String?> lastError,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> entity,
  Value<String> entityId,
  Value<String> op,
  Value<String> payload,
  Value<DateTime> createdAt,
  Value<int> attempts,
  Value<String?> lastError,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxEntry,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxEntry,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxEntry>,
          ),
          SyncOutboxEntry,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entity: entity,
                entityId: entityId,
                op: op,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entity,
                required String entityId,
                required String op,
                required String payload,
                required DateTime createdAt,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entity: entity,
                entityId: entityId,
                op: op,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxEntry,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxEntry,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxEntry>,
      ),
      SyncOutboxEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BookingsTableTableManager get bookings =>
      $$BookingsTableTableManager(_db, _db.bookings);
  $$OnlineBookingsTableTableManager get onlineBookings =>
      $$OnlineBookingsTableTableManager(_db, _db.onlineBookings);
  $$OnlineBookingNoticesTableTableManager get onlineBookingNotices =>
      $$OnlineBookingNoticesTableTableManager(_db, _db.onlineBookingNotices);
  $$OnlineBookingAlertsTableTableManager get onlineBookingAlerts =>
      $$OnlineBookingAlertsTableTableManager(_db, _db.onlineBookingAlerts);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}
