class TransactionModel {
  final int? id;
  final double amount;
  final DateTime date;
  final int categoryId;
  final int accountId;
  final String? note;

  TransactionModel({
    this.id,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.accountId,
    this.note,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      categoryId: map['cat_id'],
      accountId: map['acc_id'],
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'date': date.toIso8601String(),
      'cat_id': categoryId,
      'acc_id': accountId,
      'note': note,
    };
  }
}
