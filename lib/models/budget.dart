class Budget {
  final int? id;
  final int categoryId;
  final double amount;
  final int month;
  final int year;

  Budget({
    this.id,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      categoryId: map['cat_id'],
      amount: map['amount'],
      month: map['month'],
      year: map['year'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'cat_id': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
    };
  }
}
