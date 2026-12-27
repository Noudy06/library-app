class AdminCategory {
  final int id;
  final String nameAr;
  final String? nameEn;

  const AdminCategory({required this.id, required this.nameAr, this.nameEn});

  String name(bool isArabic) =>
      (!isArabic && nameEn != null && nameEn!.isNotEmpty) ? nameEn! : nameAr;

  // أسماء الحقول ممكن تتغير بعد ما أشوف CategoryController
  factory AdminCategory.fromJson(Map<String, dynamic> j) => AdminCategory(
    id: int.parse(j['id'].toString()),
    nameAr: (j['name_ar'] ?? j['name'] ?? '').toString(),
    nameEn: j['name_en']?.toString(),
  );
}

class AdminBook {
  final int id;
  final int categoryId;
  final String nameAr;
  final String? nameEn;
  final String authorAr;
  final String? authorEn;
  final String descriptionAr;
  final String? descriptionEn;
  final double price;
  final int quantity;

  const AdminBook({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    this.nameEn,
    required this.authorAr,
    this.authorEn,
    required this.descriptionAr,
    this.descriptionEn,
    required this.price,
    required this.quantity,
  });

  static String _pick(bool ar, String a, String? e) =>
      (!ar && e != null && e.isNotEmpty) ? e : a;

  String name(bool isArabic) => _pick(isArabic, nameAr, nameEn);
  String author(bool isArabic) => _pick(isArabic, authorAr, authorEn);
  String description(bool isArabic) =>
      _pick(isArabic, descriptionAr, descriptionEn);

  factory AdminBook.fromJson(Map<String, dynamic> j) => AdminBook(
    id: int.parse(j['id'].toString()),
    categoryId: int.parse(j['category_id'].toString()),
    nameAr: (j['name_ar'] ?? '').toString(),
    nameEn: j['name_en']?.toString(),
    authorAr: (j['author_ar'] ?? '').toString(),
    authorEn: j['author_en']?.toString(),
    descriptionAr: (j['description_ar'] ?? '').toString(),
    descriptionEn: j['description_en']?.toString(),
    // لارفيل بيرجّع الـ decimal كنص مثل "12.00"
    price: double.parse(j['price'].toString()),
    quantity: int.parse(j['quantity'].toString()),
  );

  // الحقول الإنكليزية الفاضية ما بنرسلها
  Map<String, dynamic> toJson() => {
    'category_id': categoryId,
    'name_ar': nameAr,
    if (nameEn != null && nameEn!.isNotEmpty) 'name_en': nameEn,
    'author_ar': authorAr,
    if (authorEn != null && authorEn!.isNotEmpty) 'author_en': authorEn,
    'description_ar': descriptionAr,
    if (descriptionEn != null && descriptionEn!.isNotEmpty)
      'description_en': descriptionEn,
    'price': price,
    'quantity': quantity,
  };
}