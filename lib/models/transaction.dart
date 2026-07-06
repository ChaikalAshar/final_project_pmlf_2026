class Category {
  final int id;
  final String name;
  final String type;

  Category({required this.id, required this.name, required this.type});

  // Factory untuk Deserialisasi JSON ke Objek Category
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      type: json['type'],
    );
  }
}

class Transaction {
  final int id;
  final int categoryId;
  final double amount;
  final String? description;
  final String transactionDate;
  final Category? category; // Relasi ke objek Category

  Transaction({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.description,
    required this.transactionDate,
    this.category,
  });

  // Factory untuk Deserialisasi JSON ke Objek Transaction
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      categoryId: json['category_id'],
      amount: double.parse(json['amount'].toString()),
      description: json['description'],
      transactionDate: json['transaction_date'],
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
    );
  }
}
