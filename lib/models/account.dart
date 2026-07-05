class Account {
  final int? id;
  final String name;
  final double balance;
  final String icon; // 'wallet', 'card', 'digital', 'cash', 'savings'

  Account({
    this.id,
    required this.name,
    this.balance = 0.0,
    this.icon = 'wallet',
  });

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      name: map['name'],
      balance: (map['balance'] as num).toDouble(),
      icon: map['icon'] ?? 'wallet',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'balance': balance,
      'icon': icon,
    };
  }

  @override
  bool operator ==(Object other) => other is Account && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
