class TransactionModel {
  final int? id;
  final String description;
  final int amount;
  final String date;
  final int categoryId;
  final int? walletId;

  TransactionModel({
    this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.categoryId,
    this.walletId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'date': date,
      'category_id': categoryId,
      'wallet_id': walletId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      description: map['description'],
      amount: map['amount'],
      date: map['date'],
      categoryId: map['category_id'],
      walletId: map['wallet_id'],
    );
  }
}
