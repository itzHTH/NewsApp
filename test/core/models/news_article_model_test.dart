import 'package:flutter_test/flutter_test.dart';
import 'package:news/core/models/news_article_model.dart';

void main() {
  group('NewsArticleModel tests', () {
    test('fromJson maps json to model', () {
      final json = {
        'author': 'author',
        'title': 'title',
        'description': 'description',
        'url': 'url',
        'urlToImage': 'urlToImage',
        'publishedAt': '2026-01-01T00:00:00.000Z',
        'content': 'content',
      };

      final model = NewsArticleModel.fromJson(json);

      expect(
        model,
        NewsArticleModel(
          author: json['author'],
          title: json['title'],
          description: json['description'],
          url: json['url'],
          urlToImage: json['urlToImage'],
          publishedAt: DateTime.parse(json['publishedAt'] ?? ""),
          content: json['content'],
        ),
      );
    });

    test('toJson maps model to json', () {
      final model = NewsArticleModel(
        author: 'author',
        title: 'title',
        description: 'description',
        url: 'url',
        urlToImage: 'urlToImage',
        publishedAt: DateTime.parse('2026-01-01T00:00:00.000Z'),
        content: 'content',
      );

      final json = model.toJson();

      expect(json['author'], 'author');
      expect(json['title'], 'title');
      expect(json['description'], 'description');
      expect(json['url'], 'url');
      expect(json['urlToImage'], 'urlToImage');
      expect(json['publishedAt'], '2026-01-01T00:00:00.000Z');
      expect(json['content'], 'content');
    });

    test('toJson handles null values', () {
      const model = NewsArticleModel(
        author: null,
        title: null,
        description: null,
        url: null,
        urlToImage: null,
        publishedAt: null,
        content: null,
      );

      final json = model.toJson();

      expect(json['author'], isNull);
      expect(json['title'], isNull);
      expect(json['description'], isNull);
      expect(json['url'], isNull);
      expect(json['urlToImage'], isNull);
      expect(json['publishedAt'], isNull);
      expect(json['content'], isNull);
    });
  });
}
