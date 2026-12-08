import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/pagination/page_info.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/viewmodel/vertical_plant_card_list_cubit.dart';

/// Serves pages from a script; `null` entries simulate a failure.
class _FakeRepo extends IVerticalPlantCardListRepository {
  _FakeRepo(this.pages, {this.lastPage});

  final Map<int, List<int>?> pages;
  final int? lastPage;
  final List<int> requested = [];

  @override
  Future<Either<Failure, PlantModel>> getPlantsByCategory(
      QueryParametersModel q,
      {CancelToken? cancelToken}) async {
    final page = q.page!;
    requested.add(page);
    final ids = pages[page];
    if (ids == null) return const Left(NetworkFailure());
    return Right(PlantModel(
      data: ids.map((id) => PlantData(id: id)).toList(),
      rawItemCount: ids.length,
      pageInfo: PageInfo(currentPage: page, lastPage: lastPage ?? pages.length),
    ));
  }
}

List<int?> _ids(VerticalPlantCardListCubit c) =>
    (c.state as VerticalPlantCardListSuccessState)
        .plants
        .data!
        .map((p) => p.id)
        .toList();

void main() {
  const query = QueryParametersModel(indoor: 1);

  test('stops at last_page even when a page is short', () async {
    final repo = _FakeRepo({
      1: [1, 2],
      2: [3]
    });
    final cubit = VerticalPlantCardListCubit(repo);

    await cubit.loadPlants(query);
    expect(cubit.hasReachedMax, isFalse); // 2 items < per_page, but page 1/2
    await cubit.loadMorePlants();
    expect(_ids(cubit), [1, 2, 3]);
    expect(cubit.hasReachedMax, isTrue);

    await cubit.loadMorePlants(); // no-op
    expect(repo.requested, [1, 2]);
  });

  test('failed next page keeps the list and can be retried', () async {
    final pages = <int, List<int>?>{
      1: [1, 2],
      2: null
    };
    final repo = _FakeRepo(pages, lastPage: 2);
    final cubit = VerticalPlantCardListCubit(repo);

    await cubit.loadPlants(query);
    await cubit.loadMorePlants();
    final failed = cubit.state as VerticalPlantCardListSuccessState;
    expect(failed.loadMoreError, isNotNull);
    expect(_ids(cubit), [1, 2]);

    pages[2] = [3];
    await cubit.loadMorePlants(); // retry
    expect(_ids(cubit), [1, 2, 3]);
    expect((cubit.state as VerticalPlantCardListSuccessState).loadMoreError,
        isNull);
  });

  test('drops duplicates and skips pages that add nothing', () async {
    final repo = _FakeRepo({
      1: [1, 2],
      2: [2],
      3: [3]
    });
    final cubit = VerticalPlantCardListCubit(repo);

    await cubit.loadPlants(query);
    await cubit.loadMorePlants();
    expect(_ids(cubit), [1, 2, 3]);
    expect(repo.requested, [1, 2, 3]);
  });

  test('showFirstPage continues from page 2', () async {
    final repo = _FakeRepo({
      1: [1],
      2: [2]
    });
    final cubit = VerticalPlantCardListCubit(repo);

    await cubit.showFirstPage(
      query,
      PlantModel(
        data: [PlantData(id: 1)],
        rawItemCount: 1,
        pageInfo: const PageInfo(currentPage: 1, lastPage: 2),
      ),
    );
    await cubit.loadMorePlants();
    expect(_ids(cubit), [1, 2]);
    expect(repo.requested, [2]);
  });

  test('failed refresh keeps the current list', () async {
    final pages = <int, List<int>?>{
      1: [1],
      2: [2]
    };
    final repo = _FakeRepo(pages, lastPage: 2);
    final cubit = VerticalPlantCardListCubit(repo);

    await cubit.loadPlants(query);
    pages[1] = null;
    await cubit.refreshPlants();
    final state = cubit.state as VerticalPlantCardListSuccessState;
    expect(state.refreshError, isNotNull);
    expect(_ids(cubit), [1]);
  });
}
