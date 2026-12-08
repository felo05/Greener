import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/pagination/page_info.dart';
import 'package:greener/core/utils/json.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

void main() {
  group('JsonReader', () {
    final json = <String, dynamic>{
      'n': 3.0,
      's': 'x',
      'b': true,
      'premium': 'Upgrade Plans To Premium/Supreme',
      'list': ['a', 1, null],
      'img': {'original_url': 'u'},
    };

    test('reads matching types and converts numbers', () {
      expect(json.readInt('n'), 3);
      expect(json.readString('s'), 'x');
      expect(json.readBool('b'), isTrue);
      expect(json.readStringList('list'), ['a', '1']);
      expect(json.readImageUrl('img'), 'u');
    });

    test('returns null instead of throwing on unexpected types', () {
      expect(json.readBool('premium'), isNull);
      expect(json.readInt('premium'), isNull);
      expect(json.readObject('premium'), isNull);
      expect(json.readStringList('missing'), isNull);
    });
  });

  test('PlantDetailsModel tolerates premium placeholder strings', () {
    final model = PlantDetailsModel.fromJson(<String, dynamic>{
      'id': 1,
      'indoor': 'Upgrade Plans To Premium/Supreme',
      'poisonous_to_humans': 0,
      'dimensions': 'Upgrade Plans To Premium/Supreme',
    });
    expect(model.id, 1);
    expect(model.indoor, isNull);
    expect(model.poisonousToHumans, isFalse);
    expect(model.dimensions, isNull);
  });

  test('PlantModel keeps raw count and page info', () {
    final model = PlantModel.fromJson(<String, dynamic>{
      'data': [
        {
          'id': 1,
          'sunlight': ['full sun']
        },
        {'id': 2, 'sunlight': 'Upgrade Plans To Premium/Supreme'},
      ],
      'current_page': 1,
      'last_page': 4,
    });
    expect(model.data!.map((p) => p.id), [1]); // placeholder filtered out
    expect(model.rawItemCount, 2);
    expect(model.pageInfo!.isLastPage(rawItemCount: 2), isFalse);
  });

  group('PageInfo.isLastPage', () {
    test('uses last_page when known', () {
      expect(
          const PageInfo(currentPage: 3, lastPage: 3)
              .isLastPage(rawItemCount: 30),
          isTrue);
    });
    test('falls back to item counts', () {
      expect(const PageInfo().isLastPage(rawItemCount: 0), isTrue);
      expect(const PageInfo(perPage: 30).isLastPage(rawItemCount: 12), isTrue);
      expect(const PageInfo(perPage: 30).isLastPage(rawItemCount: 30), isFalse);
    });
  });

  group('QueryParametersModel.copyWith', () {
    const base = QueryParametersModel(indoor: 1, q: 'rose', page: 2);

    test('keeps omitted fields', () {
      expect(base.copyWith(page: 3),
          const QueryParametersModel(indoor: 1, q: 'rose', page: 3));
    });

    test('clears a field passed as null', () {
      final cleared = base.copyWith(indoor: null);
      expect(cleared.indoor, isNull);
      expect(cleared.toJson(), {'q': 'rose', 'page': 2});
    });
  });
}
