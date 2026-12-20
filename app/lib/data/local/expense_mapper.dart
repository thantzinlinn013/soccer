import 'package:drift/drift.dart';

import '../../domain/models/expense.dart';
import '../../domain/models/expense_category.dart';
import 'app_database.dart';

extension ExpenseRowMapper on ExpenseRow {
  Expense toDomain() {
    return Expense(
      id: id,
      date: date,
      category: ExpenseCategory.fromValue(category),
      amount: amount,
      note: note,
      deletedAt: deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      syncStatus: syncStatus,
      lastError: lastError,
    );
  }
}

extension ExpenseDomainMapper on Expense {
  ExpensesCompanion toCompanion() {
    return ExpensesCompanion(
      id: Value(id),
      date: Value(date),
      category: Value(category.value),
      amount: Value(amount),
      note: Value(note),
      deletedAt: Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
      lastError: Value(lastError),
    );
  }

  /// Payload stored in the sync outbox. Mirrors the API shape (`_id`).
  Map<String, dynamic> toSyncJson() {
    return {
      '_id': id,
      'date': date,
      'category': category.value,
      'amount': amount,
      'note': note,
      'deletedAt': deletedAt?.toUtc().toIso8601String(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }
}
