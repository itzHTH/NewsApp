import 'package:bloc_test/bloc_test.dart';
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
    blocTest<CategoryCubit, CategoryState>(
      'emits [Loading, Loaded] when repository succeeds',
      setUp: () {
        when(
          () => newsRepository.getEverything(any()),
        ).thenAnswer((_) async => articles);
      },
      build: () => cubit,
      act: (cubit) => cubit.getCategoryArticles(),
      expect: () => [
        CategoryLoading(),
        CategoryLoaded(categoryArticles: articles),
      ],
      verify: (_) {
        verify(() => newsRepository.getEverything('general')).called(1);
      },
    );

    blocTest<CategoryCubit, CategoryState>(
      'emits [Loading, Error] when repository fails',
      setUp: () {
        when(
          () => newsRepository.getEverything(any()),
        ).thenThrow(Exception('Failed to fetch articles'));
      },
      build: () => cubit,
      act: (cubit) => cubit.getCategoryArticles(),
      expect: () => [
        CategoryLoading(),
        const CategoryError(message: 'Exception: Failed to fetch articles'),
      ],
      verify: (_) {
        verify(() => newsRepository.getEverything('general')).called(1);
      },
    );

    blocTest<CategoryCubit, CategoryState>(
      'uses "sports" to see if the category is passed correctly',
      setUp: () {
        when(
          () => newsRepository.getEverything(any()),
        ).thenAnswer((_) async => articles);
      },
      build: () => cubit,
      act: (cubit) => cubit.getCategoryArticles(category: 'sports'),
      verify: (_) {
        verify(() => newsRepository.getEverything('sports')).called(1);
        verifyNoMoreInteractions(newsRepository);
      },
    );
  });
}
