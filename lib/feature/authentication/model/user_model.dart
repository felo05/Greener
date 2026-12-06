import 'package:hive_ce/hive.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../../core/utils/json_converters.dart';

part 'user_model.g.dart';

/// Hive adapter and JSON (Firestore `users` documents) are both generated
/// into `user_model.g.dart`.
@HiveType(typeId: 1)
@JsonSerializable(converters: lenientConverters)
class UserModel {
  @HiveField(0)
  final String? email;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? image;

  UserModel({this.email, this.name, this.image});

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
