import 'book.dart';

class BookService {
  // لاحقاً: GET /books مع الـ token
  static Future<List<Book>> getBooks() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const [
      Book(id: 1, name: 'الأيام', category: 'سيرة', author: 'طه حسين', price: 12, copies: 5, description: 'سيرة ذاتية لأحد أعلام الأدب العربي.'),
      Book(id: 2, name: 'مئة عام من العزلة', category: 'رواية', author: 'غابرييل غارسيا ماركيز', price: 18, copies: 3, description: 'رواية عن عائلة بوينديا عبر سبعة أجيال.'),
      Book(id: 3, name: 'كليلة ودمنة', category: 'أدب', author: 'ابن المقفع', price: 10, copies: 0, description: 'حكايات على لسان الحيوان.'),
      Book(id: 4, name: 'أولاد حارتنا', category: 'رواية', author: 'نجيب محفوظ', price: 14, copies: 4, description: 'رواية رمزية عن تاريخ حارة.'),
      Book(id: 5, name: 'ثلاثية غرناطة', category: 'رواية', author: 'رضوى عاشور', price: 20, copies: 2, description: 'رواية عن سقوط غرناطة.'),
      Book(id: 6, name: 'مقدمة ابن خلدون', category: 'تاريخ', author: 'ابن خلدون', price: 25, copies: 6, description: 'مقدمة في علم العمران والتاريخ.'),
    ];
  }
}