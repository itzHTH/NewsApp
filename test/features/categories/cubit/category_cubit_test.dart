import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/core/repos/news_repositrey.dart';
import 'package:news/features/categories/cubit/category_cubit.dart';

class MockNewsRepository extends Mock implements INewsRepository {}

void main() {
  late CategoryCubit cubit;
  late MockNewsRepository newsRepository;

  final articles = [
    const NewsArticleModel(title: 'article-1', url: 'https://a.com/1'),
    const NewsArticleModel(title: 'article-2', url: 'https://a.com/2'),
  ];

  setUp(() {
    newsRepository = MockNewsRepository();
    cubit = CategoryCubit(newsRepository: newsRepository);
  });

  tearDown(() => cubit.close());

  test('initial state is CategoryLoading', () {
    expect(cubit.state, CategoryLoading());
  });

  group('getCategoryArticles', () {
    test('emits [Loading, Loaded] when repository succeeds', () async {
      when(
        () => newsRepository.getEverything(any()),
      ).thenAnswer((_) async => articles);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          CategoryLoading(),
          CategoryLoaded(categoryArticles: articles),
        ]),
      );

      await cubit.getCategoryArticles();

      await expectation;
    });

    test('emits [Loading, Error] when repository throws', () async {
      when(
        () => newsRepository.getEverything(any()),
      ).thenThrow(Exception('boom'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          CategoryLoading(),
          const CategoryError(message: 'Exception: boom'),
        ]),
      );

      await cubit.getCategoryArticles();

      await expectation;
    });

    test('uses "general" as the default category', () async {
      when(
        () => newsRepository.getEverything(any()),
      ).thenAnswer((_) async => articles);

      await cubit.getCategoryArticles();

      verify(() => newsRepository.getEverything('general')).called(1);
    });

    test('passes the given category to the repository', () async {
      when(
        () => newsRepository.getEverything(any()),
      ).thenAnswer((_) async => articles);

      await cubit.getCategoryArticles(category: 'sports');

      verify(() => newsRepository.getEverything('sports')).called(1);

      verifyNoMoreInteractions(newsRepository);
    });
  });
}
