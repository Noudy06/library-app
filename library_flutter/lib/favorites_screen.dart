import 'package:flutter/material.dart';
import 'app_background.dart';
import 'app_colors.dart';
import 'app_state.dart';
import 'app_widgets.dart';
import 'book.dart';
import 'book_cover.dart';
import 'book_details_screen.dart';
import 'book_service.dart';

class FavoritesScreen extends StatefulWidget {
  final bool isArabic;
  const FavoritesScreen({super.key, this.isArabic = true});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Book> _books = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    BookService.getBooks().then((b) {
      if (mounted) {
        setState(() {
          _books = b;
          _loading = false;
        });
      }
    });
  }

  Map<String, String> get _t => widget.isArabic
      ? {
          'title': 'المفضلة',
          'empty': 'لا يوجد كتب في المفضلة',
          'remove': 'إزالة من المفضلة',
        }
      : {
          'title': 'My Favorites',
          'empty': 'No favorite books yet',
          'remove': 'Remove from favorites',
        };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.bgBottom,
        body: AppBackground(
          child: SafeArea(
            child: Column(children: [
              AppHeader(_t['title']!),

              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator())
                    : ValueListenableBuilder<Set<int>>(
                        valueListenable: AppState.favorites,
                        builder: (_, favs, __) {
                          final list = _books
                              .where((b) => favs.contains(b.id))
                              .toList();

                          if (list.isEmpty) {
                            return Center(
                              child: Text(
                                _t['empty']!,
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 16),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final b = list[i];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.chip,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BookDetailsScreen(
                                          book: b,
                                          isArabic: widget.isArabic),
                                    ),
                                  ),
                                  child: Row(children: [
                                    SizedBox(
                                        width: 56,
                                        height: 79,
                                        child: BookCover(b)),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(b.name(widget.isArabic),
                                              style: const TextStyle(
                                                  color: AppColors.cream,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                  fontSize: 17)),
                                          const SizedBox(height: 2),
                                          Text(
                                              '${b.categoryName(widget.isArabic)} • ${b.author(widget.isArabic)}',
                                              style: const TextStyle(
                                                  color: AppColors.muted,
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: _t['remove'],
                                      icon: const Icon(Icons.star,
                                          color: AppColors.gold,
                                          size: 28),
                                      onPressed: () =>
                                          AppState.toggleFavorite(b),
                                    ),
                                  ]),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}