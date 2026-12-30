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

  factory Book.fromJson(
          Map<String, dynamic> j, Map<int, String> categoryNames) =>
      Book(
        id: j['id'],
        name: j['name_ar'],
        category: categoryNames[j['category_id']] ?? '',
        author: j['author_ar'],
        price: (j['price'] as num).toDouble(),
        copies: j['quantity'],
        description: j['description_ar'] ?? '',
      );
}