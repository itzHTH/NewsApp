import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/core/repos/bookmark_repo.dart';
import 'package:news/features/bookmark/cubit/bookmark/bookmark_cubit.dart';

class MockBookmarkRepo extends Mock implements IBookmarkRepo {}

class FakeBookmarksListenable extends ChangeNotifier {
  void fire() => notifyListeners();

  bool get isListened => hasListeners;
}

void main() {
  late BookmarkCubit bookmarkCubit;
  late MockBookmarkRepo bookmarkRepo;
  late FakeBookmarksListenable listenable;

  const article = NewsArticleModel(title: 'article', url: 'https://a.com/1');
  const otherArticle = NewsArticleModel(title: 'other', url: 'https://a.com/2');

  setUpAll(() {
    registerFallbackValue(const NewsArticleModel());
  });

  setUp(() {
    bookmarkRepo = MockBookmarkRepo();
    listenable = FakeBookmarksListenable();
    // Must be stubbed before the cubit is built: the constructor calls it.
    when(() => bookmarkRepo.getBookmarksListenable()).thenReturn(listenable);
    bookmarkCubit = BookmarkCubit(bookmarkRepo: bookmarkRepo);
  });

  test('initial state is BookmarkLoading', () {
    expect(bookmarkCubit.state, BookmarkLoading());
  });

  group('getBookmarks', () {
    blocTest<BookmarkCubit, BookmarkState>(
      'emits [Loaded] with the repository result',
      setUp: () {
        when(
          () => bookmarkRepo.getBookmarks(),
        ).thenAnswer((_) async => [article]);
      },
      build: () => bookmarkCubit,
      act: (cubit) => cubit.getBookmarks(),
      expect: () => [
        const BookmarkLoaded(bookmarkArticles: [article]),
      ],
    );

    blocTest<BookmarkCubit, BookmarkState>(
      'emits [Error] when the repository throws',
      setUp: () {
        when(
          () => bookmarkRepo.getBookmarks(),
        ).thenThrow(Exception('Failed to get bookmarks'));
      },
      build: () => bookmarkCubit,
      act: (cubit) => cubit.getBookmarks(),
      expect: () => [
        const BookmarkError(message: 'Exception: Failed to get bookmarks'),
      ],
    );
  });

  group('toggleBookmark', () {
    blocTest<BookmarkCubit, BookmarkState>(
      'saves when the article is not bookmarked',
      setUp: () {
        when(
          () => bookmarkRepo.isBookmarked(article),
        ).thenAnswer((_) async => false);
        when(() => bookmarkRepo.saveBookmark(article)).thenAnswer((_) async {});
      },
      build: () => bookmarkCubit,
      act: (cubit) => cubit.toggleBookmark(article),
      // Toggle itself emits nothing; the Hive listener drives the reload.
      expect: () => <BookmarkState>[],
      verify: (_) {
        verify(() => bookmarkRepo.saveBookmark(article)).called(1);
        verifyNever(() => bookmarkRepo.removeBookmark(any()));
      },
    );

    blocTest<BookmarkCubit, BookmarkState>(
      'removes when the article is bookmarked',
      setUp: () {
        when(
          () => bookmarkRepo.isBookmarked(article),
        ).thenAnswer((_) async => true);
        when(
          () => bookmarkRepo.removeBookmark(article),
        ).thenAnswer((_) async {});
      },
      build: () => bookmarkCubit,
      act: (cubit) => cubit.toggleBookmark(article),
      expect: () => <BookmarkState>[],
      verify: (_) {
        verify(() => bookmarkRepo.removeBookmark(article)).called(1);
        verifyNever(() => bookmarkRepo.saveBookmark(any()));
      },
    );

    blocTest<BookmarkCubit, BookmarkState>(
      'emits [Error] when the repository throws',
      setUp: () {
        when(
          () => bookmarkRepo.isBookmarked(article),
        ).thenThrow(Exception('Failed to toggle bookmark'));
      },
      build: () => bookmarkCubit,
      act: (cubit) => cubit.toggleBookmark(article),
      expect: () => [
        const BookmarkError(message: 'Exception: Failed to toggle bookmark'),
      ],
      verify: (_) {
        verifyNever(() => bookmarkRepo.saveBookmark(any()));
        verifyNever(() => bookmarkRepo.removeBookmark(any()));
      },
    );
  });

  group('bookmarks listenable', () {
    blocTest<BookmarkCubit, BookmarkState>(
      'reloads bookmarks when the storage reports a change',
      setUp: () {
        when(
          () => bookmarkRepo.getBookmarks(),
        ).thenAnswer((_) async => [article]);
      },
      build: () => bookmarkCubit,
      act: (_) => listenable.fire(),
      expect: () => [
        const BookmarkLoaded(bookmarkArticles: [article]),
      ],
      verify: (_) {
        verify(() => bookmarkRepo.getBookmarks()).called(1);
      },
    );

    test('close() removes the listener', () async {
      expect(listenable.isListened, isTrue);

      await bookmarkCubit.close();

      expect(listenable.isListened, isFalse);
    });
  });

  group('isBookmarked', () {
    blocTest<BookmarkCubit, BookmarkState>(
      'returns true when the article url is in the loaded bookmarks',
      build: () => bookmarkCubit,
      seed: () => const BookmarkLoaded(bookmarkArticles: [article]),
      verify: (cubit) {
        expect(cubit.isBookmarked(article), isTrue);
        expect(cubit.isBookmarked(otherArticle), isFalse);
      },
    );

    blocTest<BookmarkCubit, BookmarkState>(
      'returns false when the state is not Loaded',
      build: () => bookmarkCubit,
      seed: () => BookmarkLoading(),
      verify: (cubit) {
        expect(cubit.isBookmarked(article), isFalse);
      },
    );
  });
}
