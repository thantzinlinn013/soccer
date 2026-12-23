import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer/data/local/app_database.dart';
import 'package:soccer/data/repositories/expense_repository.dart';
import 'package:soccer/domain/models/expense_category.dart';
import 'package:soccer/domain/models/expense_input.dart';
import 'package:soccer/domain/validators/expense_validator.dart';

final DateTime _fixedNow = DateTime.utc(2026, 12, 13, 10, 0);

ExpenseInput _input({
  String date = '2026-12-13',
  ExpenseCategory category = ExpenseCategory.electricity,
  int amount = 50000,
  String? note,
}) {
  return ExpenseInput(
    date: date,
    category: category,
    amount: amount,
    note: note,
  );
}

void main() {
  late AppDatabase database;
  late ExpenseRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = ExpenseRepository(database, clock: () => _fixedNow);
  });

  tearDown(() => database.close());

  test('creates an expense and queues a sync outbox row', () async {
    final expense = await repository.createExpense(
      _input(category: ExpenseCategory.water, note: '  ရေဖိုး  '),
    );

    expect(expense.syncStatus, 'pending');
    expect(expense.deletedAt, isNull);
    expect(expense.note, 'ရေဖိုး');

    final stored = await repository.getByMonth('2026-12');
    expect(stored, hasLength(1));
    expect(stored.single.amount, 50000);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox, hasLength(1));
    expect(outbox.single.entity, 'expense');
    expect(outbox.single.op, 'create');
    expect(outbox.single.entityId, expense.id);
  });

  test('lists a month sorted by date then newest first', () async {
    await repository.createExpense(_input(date: '2026-12-05'));
    await repository.createExpense(_input(date: '2026-12-20'));
    await repository.createExpense(_input(date: '2026-12-13'));

    final stored = await repository.getByMonth('2026-12');
    expect(stored.map((expense) => expense.date), [
      '2026-12-20',
      '2026-12-13',
      '2026-12-05',
    ]);
  });

  test('month filter excludes other months', () async {
    await repository.createExpense(_input(date: '2026-11-30'));
    await repository.createExpense(_input(date: '2026-12-01'));
    await repository.createExpense(_input(date: '2027-01-01'));

    expect(await repository.getByMonth('2026-12'), hasLength(1));
  });

  test('updates an expense and queues an update op', () async {
    final expense = await repository.createExpense(_input());

    final updated = await repository.updateExpense(
      current: expense,
      input: _input(amount: 60000, category: ExpenseCategory.maintenance),
    );

    expect(updated.amount, 60000);
    expect(updated.category, ExpenseCategory.maintenance);
    expect(updated.syncStatus, 'pending');

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox.map((entry) => entry.op), ['create', 'update']);
  });

  test('soft delete keeps the row but hides it from lists', () async {
    final expense = await repository.createExpense(_input());

    final deleted = await repository.softDeleteExpense(expense.id);

    expect(deleted.deletedAt, isNotNull);
    expect(deleted.isDeleted, isTrue);

    // List/report queries only see active rows.
    expect(await repository.getByMonth('2026-12'), isEmpty);

    // The row itself is still there for sync.
    final stored = await repository.getById(expense.id);
    expect(stored, isNotNull);
    expect(stored!.isDeleted, isTrue);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox.map((entry) => entry.op), ['create', 'delete']);
    expect(outbox.last.payload, contains('"deletedAt":"'));
  });

  test('deleting twice does not queue a second delete', () async {
    final expense = await repository.createExpense(_input());

    await repository.softDeleteExpense(expense.id);
    await repository.softDeleteExpense(expense.id);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox.map((entry) => entry.op), ['create', 'delete']);
  });

  test('cannot update a soft-deleted expense', () async {
    final expense = await repository.createExpense(_input());
    await repository.softDeleteExpense(expense.id);

    expect(
      () => repository.updateExpense(
        current: expense.copyWith(deletedAt: _fixedNow),
        input: _input(amount: 70000),
      ),
      throwsA(isA<ExpenseStateException>()),
    );
  });

  test('rejects invalid input before writing', () async {
    expect(
      () => repository.createExpense(_input(amount: 0)),
      throwsA(isA<ExpenseValidationException>()),
    );

    expect(await repository.getByMonth('2026-12'), isEmpty);

    final outbox = await database.select(database.syncOutbox).get();
    expect(outbox, isEmpty);
  });

  test('validator reports date, amount and note errors', () {
    final errors = ExpenseValidator.validate(
      ExpenseInput(
        date: '2026-13-40',
        category: ExpenseCategory.electricity,
        amount: -1,
        note: 'x' * 201,
      ),
    );

    expect(errors.keys, containsAll(['date', 'amount', 'note']));
  });

  test('validator accepts a minimal valid input', () {
    expect(ExpenseValidator.validate(_input()), isEmpty);
  });

  test('creates, validates and soft-deletes custom categories', () async {
    final created = await repository.createCustomCategory('  ဂိုးဘောလုံး  ');
    expect(created.isDefault, isFalse);
    expect(created.customName, 'ဂိုးဘောလုံး');

    final categories = await repository.getCategories();
    expect(categories.map((category) => category.value), [
      ...ExpenseCategory.values.map((category) => category.value),
      created.value,
    ]);

    expect(
      () => repository.createCustomCategory('ဂိုးဘောလုံး'),
      throwsA(isA<ExpenseValidationException>()),
    );
    expect(
      () => repository.createCustomCategory('   '),
      throwsA(isA<ExpenseValidationException>()),
    );
    expect(
      () => repository.createCustomCategory('x' * 61),
      throwsA(isA<ExpenseValidationException>()),
    );

    final customExpense = await repository.createExpense(
      _input(category: created, amount: 12000),
    );
    expect(customExpense.category.value, created.value);
    final stored = await repository.getByMonth('2026-12');
    expect(stored.single.category, created);

    await repository.softDeleteCustomCategory(created.value);
    final active = await repository.getCategories();
    expect(
      active.any((category) => category.value == created.value),
      isFalse,
    );
    final all = await repository.getCategories(includeDeleted: true);
    expect(
      all.any((category) => category.value == created.value),
      isTrue,
    );

    final outbox = await database.select(database.syncOutbox).get();
    expect(
      outbox.where((entry) => entry.entity == 'expense_category').map(
        (entry) => entry.op,
      ),
      ['create', 'delete'],
    );
  });
}
