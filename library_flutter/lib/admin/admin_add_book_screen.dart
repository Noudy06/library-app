import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../custom_text_field.dart';
import 'admin_book.dart';
import 'admin_book_service.dart';
import 'admin_ui.dart';

class AdminAddBookScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback? onAdded;

  const AdminAddBookScreen({super.key, required this.isArabic, this.onAdded});

  @override
  State<AdminAddBookScreen> createState() => _AdminAddBookScreenState();
}

class _AdminAddBookScreenState extends State<AdminAddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _author = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final _desc = TextEditingController();

  List<AdminCategory> _categories = [];
  int? _categoryId;
  bool _saving = false;
  String? _error;

  Map<String, String> get _t => widget.isArabic
      ? {
    'title': 'إضافة كتاب جديد',
    'category': 'التصنيف',
    'categoryError': 'اختاري التصنيف',
    'name': 'اسم الكتاب',
    'author': 'اسم المؤلف',
    'price': 'السعر',
    'quantity': 'الكمية المتوفرة',
    'desc': 'وصف الكتاب',
    'required': 'هذا الحقل مطلوب',
    'priceError': 'أدخلي سعراً صحيحاً',
    'quantityError': 'أدخلي كمية صحيحة',
    'save': 'إضافة الكتاب',
    'added': 'تمت إضافة الكتاب',
  }
      : {
    'title': 'Add New Book',
    'category': 'Category',
    'categoryError': 'Choose a category',
    'name': 'Book name',
    'author': 'Author',
    'price': 'Price',
    'quantity': 'Available quantity',
    'desc': 'Description',
    'required': 'This field is required',
    'priceError': 'Enter a valid price',
    'quantityError': 'Enter a valid quantity',
    'save': 'Add Book',
    'added': 'Book added',
  };

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    for (final c in [_name, _author, _price, _quantity, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await AdminBookService.getCategories();
      if (!mounted) return;
      setState(() => _categories = cats);
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await AdminBookService.addBook(AdminBook(
        id: 0,
        categoryId: _categoryId!,
        nameAr: _name.text.trim(),
        authorAr: _author.text.trim(),
        descriptionAr: _desc.text.trim(),
        price: double.parse(_price.text.trim()),
        quantity: int.parse(_quantity.text.trim()),
      ));
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t['added']!)));
      widget.onAdded?.call();
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? _t['required'] : null;

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 14),
      Expanded(child: b),
    ],
  );

  Widget _multiline(TextEditingController c, String label,
      {String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      maxLines: 4,
      cursorColor: AppColors.gold,
      style: const TextStyle(color: AppColors.cream),
      decoration: adminInputDecoration(label: label, icon: Icons.description),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(24),
              border:
              Border.all(color: AppColors.cream.withValues(alpha: 0.2)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _t['title']!,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 22),

                  DropdownButtonFormField<int>(
                    value: _categoryId,
                    dropdownColor: AppColors.bgMid,
                    iconEnabledColor: AppColors.gold,
                    style: const TextStyle(
                        color: AppColors.cream, fontSize: 16),
                    decoration: adminInputDecoration(
                        label: _t['category']!, icon: Icons.category),
                    items: _categories
                        .map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name(widget.isArabic)),
                    ))
                        .toList(),
                    onChanged: (v) => setState(() => _categoryId = v),
                    validator: (v) => v == null ? _t['categoryError'] : null,
                  ),
                  const SizedBox(height: 14),

                  _pair(
                    CustomTextField(
                      controller: _name,
                      label: _t['name']!,
                      icon: Icons.menu_book,
                      validator: _required,
                    ),
                    CustomTextField(
                      controller: _author,
                      label: _t['author']!,
                      icon: Icons.person,
                      validator: _required,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _pair(
                    CustomTextField(
                      controller: _price,
                      label: _t['price']!,
                      icon: Icons.attach_money,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final n = double.tryParse((v ?? '').trim());
                        return (n == null || n <= 0) ? _t['priceError'] : null;
                      },
                    ),
                    CustomTextField(
                      controller: _quantity,
                      label: _t['quantity']!,
                      icon: Icons.inventory_2,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 0)
                            ? _t['quantityError']
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  _multiline(_desc, _t['desc']!, validator: _required),

                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFFFFB4A8), fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.bgBottom,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.bgBottom,
                        ),
                      )
                          : Text(
                        _t['save']!,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}