import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news/core/models/news_article_model.dart';
import 'package:news/features/bookmark/cubit/bookmark/bookmark_cubit.dart';
import 'package:news/features/bookmark/screens/bookmark_screen.dart';

import '../../../helpers/pump_app.dart';

class MockBookmarkCubit extends MockCubit<BookmarkState>
    implements BookmarkCubit {}

final article1 = NewsArticleModel(
  title: 'First article',
  author: 'Author one',
  url: 'https://a.com/1',
  urlToImage: 'https://a.com/1.png',
  publishedAt: DateTime(2026, 1, 1),
  content: 'This is the content of the first article.',
  description: 'This is the description of the first article.',
);
final article2 = NewsArticleModel(
  title: 'Second article',
  author: 'Author two',
  url: 'https://a.com/2',
  urlToImage: 'https://a.com/2.png',
  publishedAt: DateTime(2026, 1, 2),
  content: 'This is the content of the second article.',
  description: 'This is the description of the second article.',
);

void main() {
  late MockBookmarkCubit cubit;

  setUp(() {
    cubit = MockBookmarkCubit();
  });

  setUpAll(() {
    registerFallbackValue(const NewsArticleModel());
  });

  group('bookmark screen', () {
    testWidgets('Loading → shows a progress indicator', (tester) async {
      whenListen(
        cubit,
        const Stream<BookmarkState>.empty(),
        initialState: BookmarkLoading(),
      );

      // override the default cubit
      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Error → shows the error message', (tester) async {
      whenListen(
        cubit,
        const Stream<BookmarkState>.empty(),
        initialState: const BookmarkError(message: 'Boom'),
      );

      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );

      expect(find.text('Boom'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Loaded[] → shows the empty body when no articles', (
      tester,
    ) async {
      whenListen(
        cubit,
        Stream<BookmarkState>.value(const BookmarkLoaded(bookmarkArticles: [])),
        initialState: const BookmarkLoaded(bookmarkArticles: []),
      );

      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );

      expect(find.text('No Bookmarks'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Loaded([a, b]) → shows the two items', (tester) async {
      whenListen(
        cubit,
        Stream<BookmarkState>.value(const BookmarkLoaded(bookmarkArticles: [])),
        initialState: BookmarkLoaded(bookmarkArticles: [article1, article2]),
      );

      when(() => cubit.isBookmarked(any())).thenReturn(false);

      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );
      expect(find.text('First article'), findsOneWidget);
      expect(find.text('Second article'), findsOneWidget);
    });
  });

  testWidgets('Loaded([a]) + isBookmarked true → shows the flag of bookmark', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream<BookmarkState>.value(const BookmarkLoaded(bookmarkArticles: [])),
      initialState: BookmarkLoaded(bookmarkArticles: [article1]),
    );

    when(() => cubit.isBookmarked(any())).thenReturn(true);

    await tester.pumpApp(
      BlocProvider<BookmarkCubit>.value(
        value: cubit,
        child: const BookmarkScreen(),
      ),
    );
    expect(find.text('First article'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_outlined), findsOneWidget);
  });

  testWidgets(
    'Loaded([a]) + isBookmarked false → shows the flag of non bookmark',
    (tester) async {
      whenListen(
        cubit,
        Stream<BookmarkState>.value(const BookmarkLoaded(bookmarkArticles: [])),
        initialState: BookmarkLoaded(bookmarkArticles: [article1]),
      );

      when(() => cubit.isBookmarked(any())).thenReturn(false);

      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );
      expect(find.text('First article'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_outlined), findsOneWidget);
    },
  );

  testWidgets(
    'Loaded([a]) + isBookmarked false + UnBookmark Icon → shows the flag of bookmark',
    (tester) async {
      whenListen(
        cubit,
        Stream<BookmarkState>.value(
          BookmarkLoaded(bookmarkArticles: [article1]),
        ),
        initialState: BookmarkLoaded(bookmarkArticles: [article1]),
      );

      when(() => cubit.isBookmarked(any())).thenReturn(false);
      when(() => cubit.toggleBookmark(any())).thenAnswer((_) async {});

      await tester.pumpApp(
        BlocProvider<BookmarkCubit>.value(
          value: cubit,
          child: const BookmarkScreen(),
        ),
      );
      expect(find.text('First article'), findsOneWidget);
      final unBookmarkIcon = find.byIcon(Icons.bookmark_border_outlined);

      await tester.tap(unBookmarkIcon);
      await tester.pump();
      verify(() => cubit.toggleBookmark(article1)).called(1);
    },
  );

  testWidgets('Loaded([a]) then nothing → shows empty body', (tester) async {
    whenListen(
      cubit,
      const Stream<BookmarkState>.empty(),
      initialState: BookmarkLoaded(bookmarkArticles: [article1]),
    );

    when(() => cubit.isBookmarked(any())).thenReturn(true);

    await tester.pumpApp(
      BlocProvider<BookmarkCubit>.value(
        value: cubit,
        child: const BookmarkScreen(),
      ),
    );
    expect(find.text('First article'), findsOneWidget);
    await tester.pump();

    expect(find.text('First article'), findsNothing);
  });
}
