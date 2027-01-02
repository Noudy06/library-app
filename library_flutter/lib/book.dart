String _pick(bool isArabic, String ar, String en) =>
    isArabic || en.isEmpty ? ar : en;

class BookCategory {
  final int id;
  final String nameAr;
  final String nameEn;

  const BookCategory(
      {required this.id, required this.nameAr, required this.nameEn});

  String name(bool isArabic) => _pick(isArabic, nameAr, nameEn);

  factory BookCategory.fromJson(Map<String, dynamic> j) => BookCategory(
        id: j['id'],
        nameAr: j['name_ar'],
        nameEn: j['name_en'] ?? '',
      );
}

class Book {
  final int id;
  final String nameAr;
  final String nameEn;
  final BookCategory? category;
  final String authorAr;
  final String authorEn;
  final double price;
  final int copies;
  final String descriptionAr;
  final String descriptionEn;

  const Book({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.authorAr,
    required this.authorEn,
    required this.price,
    required this.copies,
    required this.descriptionAr,
    required this.descriptionEn,
  });

  String name(bool isArabic) => _pick(isArabic, nameAr, nameEn);
  String author(bool isArabic) => _pick(isArabic, authorAr, authorEn);
  String description(bool isArabic) =>
      _pick(isArabic, descriptionAr, descriptionEn);
  String categoryName(bool isArabic) => category?.name(isArabic) ?? '';

  factory Book.fromJson(
          Map<String, dynamic> j, Map<int, BookCategory> categories) =>
      Book(
        id: j['id'],
        nameAr: j['name_ar'],
        nameEn: j['name_en'] ?? '',
        category: categories[j['category_id']],
        authorAr: j['author_ar'],
        authorEn: j['author_en'] ?? '',
        price: (j['price'] as num).toDouble(),
        copies: j['quantity'],
        descriptionAr: j['description_ar'] ?? '',
        descriptionEn: j['description_en'] ?? '',
      );
}
