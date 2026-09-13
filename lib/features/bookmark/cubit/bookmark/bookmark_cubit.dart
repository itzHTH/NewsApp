import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/core/repos/bookmark_repo.dart';

part 'bookmark_state.dart';

class BookmarkCubit extends Cubit<BookmarkState> {
  BookmarkCubit({required this.bookmarkRepo}) : super(BookmarkLoading()) {
    bookmarkRepo.getBookmarksListenable().addListener(getBookmarks);
  }

  final IBookmarkRepo bookmarkRepo;

  @override
  Future<void> close() {
    bookmarkRepo.getBookmarksListenable().removeListener(getBookmarks);
    return super.close();
  }

  Future<void> getBookmarks() async {
    try {
      emit(BookmarkLoaded(bookmarkArticles: await bookmarkRepo.getBookmarks()));
    } catch (e) {
      emit(BookmarkError(message: e.toString()));
    }
  }

  Future<void> toggleBookmark(NewsArticleModel article) async {
    try {
      if (await bookmarkRepo.isBookmarked(article)) {
        await bookmarkRepo.removeBookmark(article);
      } else {
        await bookmarkRepo.saveBookmark(article);
      }
    } catch (e) {
      emit(BookmarkError(message: e.toString()));
    }
  }

  bool isBookmarked(NewsArticleModel article) => switch (state) {
    BookmarkLoaded(:final bookmarkArticles) => bookmarkArticles.any(
      (b) => b.url == article.url,
    ),
    _ => false,
  };
}
