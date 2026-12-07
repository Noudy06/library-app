class Book {
  final int id;
  final String name;
  final String category;
  final String author;
  final double price;
  final int copies;
  final String description;

  const Book({
    required this.id,
    required this.name,
    required this.category,
    required this.author,
    required this.price,
    required this.copies,
    required this.description,
  });

  // جاهزة للربط مع الباك لاحقاً
  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: j['id'],
    name: j['name'],
    category: j['category'],
    author: j['author'],
    price: (j['price'] as num).toDouble(),
    copies: j['copies'],
    description: j['description'] ?? '',
  );
}