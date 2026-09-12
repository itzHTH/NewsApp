import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news/core/data/local/hive_helper.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/core/repos/bookmark_repo.dart';
import 'package:news/features/bookmark/models/bookmark_model.dart';

class MockHiveHelper extends Mock implements HiveHelper {}

/// Builds an article for tests. Each test overrides only what it cares about.
NewsArticleModel buildArticle({String? url = 'https://news.com/article-1'}) {
  return NewsArticleModel(
    author: 'author',
    title: 'title',
    description: 'description',
    url: url,
    urlToImage: 'urlToImage',
    publishedAt: DateTime(2026, 1, 1),
    content: 'content',
  );
}

void main() {
  late BookmarkRepoImpl repo;
  late MockHiveHelper hiveHelper;

  const url = 'https://news.com/article-1';
  final expectedKey = base64Encode(utf8.encode(url));

  // Required before any `any<BookmarkModel>()` call.
  setUpAll(() {
    registerFallbackValue(BookmarkModel());
  });

  setUp(() {
    hiveHelper = MockHiveHelper();
    repo = BookmarkRepoImpl(hiveHelper);
  });

  group('isBookmarked', () {
    test('returns false without touching Hive when url is null', () async {
      final result = await repo.isBookmarked(buildArticle(url: null));

      expect(result, isFalse);
      verifyNever(() => hiveHelper.containsKeyLazy(any()));
    });

    test('looks the article up by its base64 url key', () async {
      when(
        () => hiveHelper.containsKeyLazy(any()),
      ).thenAnswer((_) async => true);

      final result = await repo.isBookmarked(buildArticle());

      expect(result, isTrue);
      verify(() => hiveHelper.containsKeyLazy(expectedKey)).called(1);
    });

    test('returns false when the key is not stored', () async {
      when(
        () => hiveHelper.containsKeyLazy(any()),
      ).thenAnswer((_) async => false);

      final result = await repo.isBookmarked(buildArticle());

      expect(result, isFalse);
    });
  });

  group('saveBookmark', () {
    test('stores the converted model under the base64 url key', () async {
      when(
        () => hiveHelper.putLazy(any(), any<BookmarkModel>()),
      ).thenAnswer((_) async {});

      await repo.saveBookmark(buildArticle());

      // BookmarkModel is not Equatable, so capture it and assert on fields
      // instead of comparing two instances.
      final captured =
          verify(
                () => hiveHelper.putLazy(
                  expectedKey,
                  captureAny<BookmarkModel>(),
                ),
              ).captured.single
              as BookmarkModel;

      expect(captured.url, url);
      expect(captured.title, 'title');
      expect(captured.author, 'author');
    });

    test('does nothing when url is null', () async {
      await repo.saveBookmark(buildArticle(url: null));

      verifyNever(() => hiveHelper.putLazy(any(), any<BookmarkModel>()));
    });
  });

  group('removeBookmark', () {
    test('deletes the entry stored under the base64 url key', () async {
      when(() => hiveHelper.deleteLazy(any())).thenAnswer((_) async {});

      await repo.removeBookmark(buildArticle());

      verify(() => hiveHelper.deleteLazy(expectedKey)).called(1);
    });

    test('does nothing when url is null', () async {
      await repo.removeBookmark(buildArticle(url: null));

      verifyNever(() => hiveHelper.deleteLazy(any()));
    });
  });

  group('getBookmarks', () {
    test('maps stored models back to entities', () async {
      when(
        () => hiveHelper.getAllLazy<BookmarkModel>(),
      ).thenAnswer((_) async => [BookmarkModel.fromEntity(buildArticle())]);

      final result = await repo.getBookmarks();

      expect(result, [buildArticle()]);
    });

    test('returns an empty list when nothing is stored', () async {
      when(
        () => hiveHelper.getAllLazy<BookmarkModel>(),
      ).thenAnswer((_) async => []);

      final result = await repo.getBookmarks();

      expect(result, isEmpty);
    });
  });

  group('clearBookmarks', () {
    test('clears the lazy box', () async {
      when(() => hiveHelper.clearBoxLazy()).thenAnswer((_) async {});

      await repo.clearBookmarks();

      verify(() => hiveHelper.clearBoxLazy()).called(1);
    });
  });
}
