import 'expense_category.dart';

const Object _unset = Object();

class Expense {
  const Expense({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    this.note,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 'pending',
    this.lastError,
  });

  final String id;

  /// `YYYY-MM-DD` (Myanmar local date).
  final String date;
  final ExpenseCategory category;
  final int amount;
  final String? note;

  /// Soft delete timestamp; `null` = active.
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Local-only sync bookkeeping (`pending` / `synced` / `error`).
  final String syncStatus;
  final String? lastError;

  bool get isDeleted => deletedAt != null;

  Expense copyWith({
    String? date,
    ExpenseCategory? category,
    int? amount,
    Object? note = _unset,
    Object? deletedAt = _unset,
    DateTime? updatedAt,
    String? syncStatus,
    Object? lastError = _unset,
  }) {
    return Expense(
      id: id,
      date: date ?? this.date,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: identical(note, _unset) ? this.note : note as String?,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: identical(lastError, _unset)
          ? this.lastError
          : lastError as String?,
    );
  }
}
