import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/json_converters.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/search/model/disease_model.dart';
import 'package:greener/feature/search/model/faq_model.dart';

const _premium = 'Upgrade Plans To Premium/Supreme';

void main() {
  group('lenient converters', () {
    test('convert compatible values', () {
      expect(const LenientStringConverter().fromJson(12), '12');
      expect(const LenientIntConverter().fromJson('7'), 7);
      expect(const LenientIntConverter().fromJson(7.9), 7);
      expect(const LenientNumConverter().fromJson('2.5'), 2.5);
      expect(const LenientBoolConverter().fromJson(1), isTrue);
      expect(const LenientBoolConverter().fromJson('false'), isFalse);
      expect(const LenientStringListConverter().fromJson(['a', 1, null]),
          ['a', '1']);
    });

    test('return null for premium placeholders instead of throwing', () {
      expect(const LenientIntConverter().fromJson(_premium), isNull);
      expect(const LenientNumConverter().fromJson(_premium), isNull);
      expect(const LenientBoolConverter().fromJson(_premium), isNull);
      expect(const LenientStringListConverter().fromJson(_premium), isNull);
      expect(const LenientStringConverter().fromJson({'a': 1}), isNull);
    });
  });

  group('read helpers', () {
    test('readStringListOrEmpty never returns null', () {
      expect(readStringListOrEmpty(null), isEmpty);
      expect(readStringListOrEmpty(_premium), isEmpty);
      expect(readStringListOrEmpty(['x']), ['x']);
    });

    test('readImageUrl accepts an image object or a plain URL', () {
      expect(
          readImageUrl({'original_url': 'https://i/1.jpg'}), 'https://i/1.jpg');
      expect(readImageUrl('https://i/2.jpg'), 'https://i/2.jpg');
      expect(readImageUrl(null), isNull);
      expect(readImageUrl(42), isNull);
    });

    test('readFirstImageUrl takes the first image of a list', () {
      expect(
          readFirstImageUrl([
            {'original_url': 'https://i/a.jpg'},
            {'original_url': 'https://i/b.jpg'},
          ]),
          'https://i/a.jpg');
      expect(readFirstImageUrl(<Object>[]), isNull);
      expect(readFirstImageUrl(_premium), isNull);
    });

    test('readNested and readNestedList skip what is not an object', () {
      String name(Map<String, dynamic> j) => j['n'] as String;

      expect(readNested({'n': 'a'}, name), 'a');
      expect(readNested('nope', name), isNull);
      expect(
          readNestedList([
            {'n': 'a'},
            'junk',
            {'n': 'b'},
          ], name),
          ['a', 'b']);
      expect(readNestedList(null, name), isNull);
    });

    test('readJsonObject only accepts maps', () {
      expect(readJsonObject({'a': 1}), {'a': 1});
      expect(readJsonObject([1]), isNull);
    });
  });

  test('DiseaseModel parses nested sections and tolerates junk', () {
    final model = DiseaseModel.fromJson({
      'data': [
        {
          'common_name': 'Mildew',
          'scientific_name': 'Erysiphales',
          'other_name': _premium,
          'images': [
            {'original_url': 'https://i/m.jpg'}
          ],
          'description': [
            {'subtitle': 'What', 'description': 'White powder'},
          ],
          'solution': _premium,
          'host': ['Rose', 'Oak'],
        },
      ],
      'current_page': 1,
      'last_page': 3,
    });

    final d = model.data!.single;
    expect(d.commonName, 'Mildew');
    expect(d.otherName, isEmpty);
    expect(d.image, 'https://i/m.jpg');
    expect(d.descriptions!.single.title, 'What');
    expect(d.descriptions!.single.description, 'White powder');
    expect(d.solutions, isEmpty);
    expect(d.hosts, ['Rose', 'Oak']);
    expect(model.rawItemCount, 1);
    expect(model.pageInfo?.lastPage, 3);
  });

  test('FaqModel reads the default image and survives a non-map body', () {
    final model = FaqModel.fromJson({
      'data': [
        {
          'question': 'How often?',
          'answer': 'Weekly',
          'default_image': {'original_url': 'https://i/f.jpg'},
        },
      ],
    });

    expect(model.data!.single.question, 'How often?');
    expect(model.data!.single.image, 'https://i/f.jpg');
    expect(FaqModel.fromJson('error page').data, isEmpty);
  });

  test('UserModel round-trips through JSON', () {
    final user = UserModel(email: 'a@b.c', name: 'Ann', image: 'https://i/u');

    final copy = UserModel.fromJson(user.toJson());

    expect(copy.email, 'a@b.c');
    expect(copy.name, 'Ann');
    expect(copy.image, 'https://i/u');
    expect(UserModel.fromJson({'name': 5}).name, '5');
  });
}
