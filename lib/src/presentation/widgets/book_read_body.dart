import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../provider/book_read_provider.dart';
import 'divider.dart';
import 'text_parser.dart';

class BookReadBody extends StatefulWidget {
  const BookReadBody({super.key});

  @override
  State<BookReadBody> createState() => _BookReadBodyState();
}

class _BookReadBodyState extends State<BookReadBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookReadProvider>().loadBookData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookReadProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        return FutureBuilder<List<String>>(
          future: provider.bookDataFuture,
          builder: (context, AsyncSnapshot<List<String>> snapshot) {
            if (snapshot.hasData) {
              return ScrollablePositionedList.separated(
                itemCount: snapshot.data!.length,
                itemScrollController: provider.itemScrollController,
                itemPositionsListener: provider.itemPositionsListener,
                padding: EdgeInsets.symmetric(
                  horizontal: provider.getPadding(),
                ),
                initialScrollIndex: provider.currentPage,
                initialAlignment: provider.getAlignment(),
                separatorBuilder: (context, index) {
                  // Aynı fiziksel sayfada iki item varsa (sure bölünmesi)
                  // aralarında sayfa çizgisi gösterme.
                  final pages = provider.itemPageNumbers;
                  if (pages.isNotEmpty) {
                    final nextIdx = index + 1;
                    if (nextIdx < pages.length &&
                        pages[index] == pages[nextIdx]) {
                      return const SizedBox(height: 20);
                    }
                    final pageNum = nextIdx < pages.length
                        ? pages[nextIdx]
                        : pages.last;
                    return AppDivider(pageNumber: pageNum);
                  }
                  return AppDivider(
                    pageNumber: index + 1 + provider.selectedBook.firstPage,
                  );
                },
                itemBuilder: (context, index) {
                  final isBookmarked = provider.bookmarks.any(
                    (bookmark) => bookmark.itemIndex == index,
                  );
                
                  return _BookTextItem(
                    text: snapshot.data![index],
                    isBookmarked: isBookmarked,
                  );
                },
              );
            } else if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()));
            } else {
              return const Center(child: CircularProgressIndicator.adaptive());
            }
          },
        );
      },
    );
  }
}

class _BookTextItem extends StatelessWidget {
  const _BookTextItem({
    required this.text,
    required this.isBookmarked,
  });

  final String text;
  final bool isBookmarked;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(right: isBookmarked ? 36 : 0),
          child: RisaleTextParser(text: text),
        ),

        if (isBookmarked)
          Positioned(
            top: 16,
            right: -18,
            child: Container(
              width: 46,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.bookmark_rounded,
                  color: Color(0xFFC93A35),
                  size: 34,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
