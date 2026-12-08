import 'package:flutter_test/flutter_test.dart';
import 'package:greener/feature/search/viewmodel/search_history_cubit.dart';

import 'helpers/firebase_fakes.dart';

void main() {
  late InMemoryStorage storage;
  late SearchHistoryCubit cubit;

  setUp(() {
    storage = InMemoryStorage();
    cubit = SearchHistoryCubit(storage);
  });
  tearDown(() => cubit.close());

  test('starts from the saved history', () {
    storage.searchHistory = ['rose', 'fern'];
    expect(SearchHistoryCubit(storage).state, ['rose', 'fern']);
  });

  test('saves newest first and persists', () async {
    await cubit.save('rose');
    cubit.endTyping();
    await cubit.save('fern');

    expect(cubit.state, ['fern', 'rose']);
    expect(storage.searchHistory, ['fern', 'rose']);
  });

  test('saves made while typing replace each other', () async {
    await cubit.save('r');
    await cubit.save('ro');
    await cubit.save('rose');

    expect(cubit.state, ['rose']);
  });

  test('typing never replaces an entry that was already there', () async {
    storage.searchHistory = ['rose'];
    cubit = SearchHistoryCubit(storage);

    await cubit.save('rose'); // e.g. tapped from the history
    await cubit.save('rosemary');

    expect(cubit.state, ['rosemary', 'rose']);
  });

  test('endTyping starts a new entry', () async {
    await cubit.save('rose');
    cubit.endTyping();
    await cubit.save('rosemary');

    expect(cubit.state, ['rosemary', 'rose']);
  });

  test('moves a repeated query to the top, ignoring case and spaces', () async {
    await cubit.save('Rose');
    cubit.endTyping();
    await cubit.save('fern');
    cubit.endTyping();
    await cubit.save('  rose ');

    expect(cubit.state, ['rose', 'fern']);
  });

  test('keeps at most maxEntries', () async {
    for (var i = 0; i < SearchHistoryCubit.maxEntries + 3; i++) {
      await cubit.save('q$i');
      cubit.endTyping();
    }

    expect(cubit.state, hasLength(SearchHistoryCubit.maxEntries));
    expect(cubit.state.first, 'q${SearchHistoryCubit.maxEntries + 2}');
  });

  test('ignores blank queries', () async {
    await cubit.save('   ');
    expect(cubit.state, isEmpty);
  });

  test('remove and clear', () async {
    await cubit.save('rose');
    cubit.endTyping();
    await cubit.save('fern');

    await cubit.remove('ROSE');
    expect(cubit.state, ['fern']);

    await cubit.clear();
    expect(cubit.state, isEmpty);
    expect(storage.searchHistory, isEmpty);
  });
}
