enum ExpenseCategory {
  electricity('electricity'),
  water('water'),
  maintenance('maintenance'),
  staff('staff'),
  football('football');

  const ExpenseCategory(this.value);

  /// Server / sync value.
  final String value;

  static ExpenseCategory fromValue(String value) {
    for (final category in ExpenseCategory.values) {
      if (category.value == value) return category;
    }
    return ExpenseCategory.electricity;
  }
}
