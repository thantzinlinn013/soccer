/// Built-in expense categories plus owner-defined custom categories.
///
/// Equality/hashCode use [value] (the stored category key), so maps keyed by
/// category keep working after a custom category is loaded from SQLite.
class ExpenseCategory {
  const ExpenseCategory._(this.value, {this.customName});

  /// Creates an owner-defined category whose key is a UUID.
  const ExpenseCategory.custom({required String id, String? name})
    : this._(id, customName: name);

  static const ExpenseCategory electricity = ExpenseCategory._('electricity');
  static const ExpenseCategory water = ExpenseCategory._('water');
  static const ExpenseCategory maintenance = ExpenseCategory._(
    'maintenance',
  );
  static const ExpenseCategory staff = ExpenseCategory._('staff');
  static const ExpenseCategory football = ExpenseCategory._('football');

  /// The five default categories; custom categories are appended at runtime.
  static const List<ExpenseCategory> values = [
    electricity,
    water,
    maintenance,
    staff,
    football,
  ];

  /// Server / sync / SQLite key (default word or custom UUID).
  final String value;

  /// Display name for custom categories.
  final String? customName;

  bool get isDefault => ExpenseCategory.values.any((item) => item.value == value);

  static ExpenseCategory fromValue(String value) {
    for (final category in values) {
      if (category.value == value) return category;
    }
    return ExpenseCategory.custom(id: value);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategory && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ExpenseCategory($value)';
}
