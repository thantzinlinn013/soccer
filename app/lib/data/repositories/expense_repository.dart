import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/mm_time.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/expense_input.dart';
import '../../domain/validators/expense_validator.dart';
import '../../domain/validators/validation_error.dart';
import '../local/app_database.dart';
import '../local/expense_mapper.dart';

class ExpenseValidationException implements Exception {
  ExpenseValidationException(this.errors);

  final Map<String, String> errors;

  @override
  String toString() => errors.values.join(', ');
}

class ExpenseNotFoundException implements Exception {
  ExpenseNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'Expense not found: $id';
}

class ExpenseStateException implements Exception {
  ExpenseStateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local-first expense store with **soft delete**.
///
/// Active queries always filter `deletedAt is null`. Deletes set the
/// tombstone and queue a `delete` operation for Phase 6 sync.
class ExpenseRepository {
  ExpenseRepository(this._db, {Uuid? uuid, DateTime Function()? clock})
    : _uuid = uuid ?? const Uuid(),
      _clock = clock ?? MmtTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Stream<List<Expense>> watchByMonth(String month) {
    final query = _db.select(_db.expenses)
      ..where((table) => _activeMonthFilter(table, month))
      ..orderBy([
        (table) => OrderingTerm.desc(table.date),
        (table) => OrderingTerm.desc(table.createdAt),
      ]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toDomain()).toList(),
    );
  }

  Future<List<Expense>> getByMonth(String month) async {
    final query = _db.select(_db.expenses)
      ..where((table) => _activeMonthFilter(table, month))
      ..orderBy([
        (table) => OrderingTerm.desc(table.date),
        (table) => OrderingTerm.desc(table.createdAt),
      ]);

    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList();
  }

  /// Returns the row even when soft-deleted (used by sync/tests).
  Future<Expense?> getById(String id) async {
    final query = _db.select(_db.expenses)
      ..where((table) => table.id.equals(id));

    final row = await query.getSingleOrNull();
    return row?.toDomain();
  }

  /// Default categories followed by the owner's active custom categories.
  Stream<List<ExpenseCategory>> watchCategories({bool includeDeleted = false}) {
    final query = _db.select(_db.expenseCategories);
    if (!includeDeleted) {
      query.where((table) => table.deletedAt.isNull());
    }
    query.orderBy([(table) => OrderingTerm.asc(table.name)]);

    return query.watch().map(
      (rows) => [
        ...ExpenseCategory.values,
        ...rows.map((row) => row.toDomain()),
      ],
    );
  }

  Future<List<ExpenseCategory>> getCategories({bool includeDeleted = false}) async {
    final query = _db.select(_db.expenseCategories);
    if (!includeDeleted) {
      query.where((table) => table.deletedAt.isNull());
    }
    query.orderBy([(table) => OrderingTerm.asc(table.name)]);
    final rows = await query.get();
    return [
      ...ExpenseCategory.values,
      ...rows.map((row) => row.toDomain()),
    ];
  }

  /// Adds an owner-defined category and queues it for sync.
  Future<ExpenseCategory> createCustomCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ExpenseValidationException({
        'name': ValidationError.categoryNameRequired,
      });
    }
    if (trimmed.length > 60) {
      throw ExpenseValidationException({
        'name': ValidationError.categoryNameTooLong,
      });
    }

    final existing = await getCategories(includeDeleted: true);
    final lowered = trimmed.toLowerCase();
    final duplicate = existing.any(
      (category) =>
          (category.customName ?? category.value).trim().toLowerCase() ==
          lowered,
    );
    if (duplicate) {
      throw ExpenseValidationException({
        'name': ValidationError.categoryDuplicate,
      });
    }

    final now = _clock().toUtc();
    final id = _uuid.v4();
    final row = ExpenseCategoryRow(
      id: id,
      name: trimmed,
      deletedAt: null,
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _db.into(_db.expenseCategories).insert(row);
      await _enqueueCategory('create', row, now);
    });

    return row.toDomain();
  }

  /// Soft delete keeps the name for historical expenses/reports.
  Future<void> softDeleteCustomCategory(String id) async {
    final query = _db.select(_db.expenseCategories)
      ..where((table) => table.id.equals(id));
    final current = await query.getSingleOrNull();
    if (current == null || current.deletedAt != null) return;

    final now = _clock().toUtc();
    final updated = current.copyWith(
      deletedAt: Value(now),
      updatedAt: now,
      syncStatus: 'pending',
      lastError: const Value(null),
    );

    await _db.transaction(() async {
      await (_db.update(_db.expenseCategories)
            ..where((table) => table.id.equals(id)))
          .write(
            ExpenseCategoriesCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
              syncStatus: const Value('pending'),
              lastError: const Value(null),
            ),
          );
      await _enqueueCategory('delete', updated, now);
    });
  }

  Future<Expense> createExpense(ExpenseInput input) async {
    _validate(input);

    final now = _clock().toUtc();
    final expense = Expense(
      id: _uuid.v4(),
      date: input.date,
      category: input.category,
      amount: input.amount,
      note: _nullIfBlank(input.note),
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );

    await _db.transaction(() async {
      await _db.into(_db.expenses).insert(expense.toCompanion());
      await _enqueue('create', expense, now);
    });

    return expense;
  }

  Future<Expense> updateExpense({
    required Expense current,
    required ExpenseInput input,
  }) async {
    _validate(input);

    if (current.isDeleted) {
      throw ExpenseStateException(ValidationError.deletedCannotEdit);
    }

    final now = _clock().toUtc();
    final updated = current.copyWith(
      date: input.date,
      category: input.category,
      amount: input.amount,
      note: _nullIfBlank(input.note),
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _write(updated);
      await _enqueue('update', updated, now);
    });

    return updated;
  }

  /// Soft delete — keeps the row and stamps `deletedAt`.
  Future<Expense> softDeleteExpense(String id) async {
    final current = await _require(id);
    if (current.isDeleted) return current;

    final now = _clock().toUtc();
    final updated = current.copyWith(
      deletedAt: now,
      updatedAt: now,
      syncStatus: 'pending',
      lastError: null,
    );

    await _db.transaction(() async {
      await _write(updated);
      await _enqueue('delete', updated, now);
    });

    return updated;
  }

  void _validate(ExpenseInput input) {
    final errors = ExpenseValidator.validate(input);
    if (errors.isNotEmpty) {
      throw ExpenseValidationException(errors);
    }
  }

  Future<Expense> _require(String id) async {
    final expense = await getById(id);
    if (expense == null) throw ExpenseNotFoundException(id);
    return expense;
  }

  Future<void> _write(Expense expense) {
    final query = _db.update(_db.expenses)
      ..where((table) => table.id.equals(expense.id));
    return query.write(expense.toCompanion());
  }

  Future<void> _enqueue(String operation, Expense expense, DateTime now) {
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: 'expense',
            entityId: expense.id,
            op: operation,
            payload: jsonEncode(expense.toSyncJson()),
            createdAt: now,
          ),
        );
  }

  Future<void> _enqueueCategory(
    String operation,
    ExpenseCategoryRow category,
    DateTime now,
  ) {
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: 'expense_category',
            entityId: category.id,
            op: operation,
            payload: jsonEncode(category.toCategorySyncJson()),
            createdAt: now,
          ),
        );
  }

  Expression<bool> _activeMonthFilter($ExpensesTable table, String month) {
    return table.date.isBiggerOrEqualValue('$month-01') &
        table.date.isSmallerOrEqualValue('$month-31') &
        table.deletedAt.isNull();
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
