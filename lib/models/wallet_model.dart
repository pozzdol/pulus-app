class WalletModel {
  final int? id;
  final String name;
  final int initialBalance;

  WalletModel({this.id, required this.name, this.initialBalance = 0});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'initial_balance': initialBalance};
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'],
      name: map['name'],
      initialBalance: map['initial_balance'] ?? 0,
    );
  }
}
