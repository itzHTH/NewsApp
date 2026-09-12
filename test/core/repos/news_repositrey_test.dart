import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news/core/data/remote/api_config.dart';
import 'package:news/core/data/remote/api_service.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/core/repos/news_repositrey.dart';

class MockApiService extends Mock implements IApiService {}

List<Map<String, dynamic>> buildArticles() {
  return [
    {
      'author': 'author',
      'title': 'title',
      'description': 'description',
      'url': 'url',
      'urlToImage': 'urlToImage',
      'publishedAt': '2026-01-01T00:00:00.000Z',
      'content': 'content',
    },
    {
      'author': 'author',
      'title': 'title',
      'description': 'description',
      'url': 'url',
      'urlToImage': 'urlToImage',
      'publishedAt': '2026-01-01T00:00:00.000Z',
      'content': 'content',
    },
  ];
}

void main() {
  late NewsRepositoryImpl repo;
  late MockApiService apiService;

  setUp(() {
    apiService = MockApiService();
    repo = NewsRepositoryImpl(apiService: apiService);
  });

  group('getTopHeadlines Tests', () {
    test('returns a empty list ', () async {
      when(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => []);

      final result = await repo.getTopHeadlines('sports');
      expect(result, isEmpty);
      verify(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: {'category': 'sports'},
        ),
      ).called(1);
    });

    test('returns a list of NewsArticleModel', () async {
      when(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => buildArticles());

      final result = await repo.getTopHeadlines('sports');
      expect(
        result,
        buildArticles().map((e) => NewsArticleModel.fromJson(e)).toList(),
      );
      verify(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: {'category': 'sports'},
        ),
      ).called(1);
    });

    test('throws an exception when apiService throws', () async {
      when(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(Exception('error'));

      await expectLater(
        () => repo.getTopHeadlines('sports'),
        throwsA(isA<Exception>()),
      );
      verify(
        () => apiService.get(
          ApiConfig.topHeadlinesEndpoint,
          queryParameters: {'category': 'sports'},
        ),
      ).called(1);
    });
  });

  group('getEverything Tests', () {
    test('returns a empty list ', () async {
      when(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => []);

      final result = await repo.getEverything('query');
      expect(result, isEmpty);
      verify(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: {'q': 'query'},
        ),
      ).called(1);
    });

    test('returns a list of NewsArticleModel', () async {
      when(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((_) async => buildArticles());

      final result = await repo.getEverything('query');
      expect(
        result,
        buildArticles().map((e) => NewsArticleModel.fromJson(e)).toList(),
      );

      verify(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: {'q': 'query'},
        ),
      ).called(1);
    });

    test('throws an exception when apiService throws', () async {
      when(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(Exception('error'));

      await expectLater(
        () => repo.getEverything('query'),
        throwsA(isA<Exception>()),
      );
      verify(
        () => apiService.get(
          ApiConfig.everythingEndpoint,
          queryParameters: {'q': 'query'},
        ),
      ).called(1);
    });
  });
}
