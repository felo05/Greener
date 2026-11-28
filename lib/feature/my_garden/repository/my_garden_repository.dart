import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/interface/i_storage_service.dart';
import '../../../core/services/notification_helper.dart';
import 'i_my_garden_repository.dart';

class MyGardenRepository implements IMyGardenRepository {
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;
  Set<int>? _myGardenIds;
  Set<PlantData>? _myGardenPlants;
  final IStorageService storageService;

  MyGardenRepository(this.storageService);

  void _addPlantInFirebase(PlantData plant) {
    _fireStore
        .collection('plant')
        .doc(plant.id!.toString())
        .set(plant.toJson());
  }

  Future<bool> _checkPlantInFirebase(PlantData plant) async {
    try {
      return (await _fireStore
              .collection('plant')
              .doc(plant.id!.toString())
              .get())
          .exists;
    } catch (e) {
      // If we can't check, assume it doesn't exist to be safe
      return false;
    }
  }

  Future<Map<String, dynamic>?> _getPlantNotificationData(PlantData plant) async {
    try {
      final response = await Gemini.instance.prompt(parts: [
        Part.text(
            "For ${plant.commonName}, provide the average sunlight duration in hours and the average watering period as a JSON object in the following format: {sunlight_duration: number, average_watering_period: {value: number, unit: times per [day/week]}}. Return only the JSON object without any additional text or formatting.")
      ]);

      if (response?.output != null) {
        String jsonString = response!.output!;
        // Clean up the response to extract JSON
        if (jsonString.startsWith('```json')) {
          jsonString = jsonString.substring(7, jsonString.length - 4);
        }
        return jsonDecode(jsonString);
      }
    } catch (e) {
      return {
        "sunlight_duration": 6,
        "average_watering_period": {"value": 2, "unit": "times per week"}
      };
    }
    return null;
  }

  @override
  Future<void> addPlant(PlantData plant) async {
    try {
      _myGardenIds ??= <int>{};
      _myGardenIds!.add(plant.id!);

      if (!(await _checkPlantInFirebase(plant))) {
        final notificationData = await _getPlantNotificationData(plant);
        if (notificationData != null) {
          plant.notification = notificationData;
        }
        _addPlantInFirebase(plant);
      }

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "garden": FieldValue.arrayUnion([plant.id!])
      });

      // Handle notifications
      if (plant.notification != null) {
        Map<String, dynamic> data = Map.from(plant.notification!);
        data["id"] = plant.id;
        data["common_name"] = plant.commonName;
        storageService.addNotificationData(data);
        NotificationHelper.notificationData.add(data);
        NotificationHelper.startDailyNotifications();
      }

      // Update cache instead of invalidating
      _myGardenPlants?.add(plant);
    } catch (e) {
      _myGardenIds?.remove(plant.id!);
      rethrow;
    }
  }

  @override
  Future<void> removePlant(PlantData plant) async {
    try {
      _myGardenIds?.remove(plant.id!);

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "garden": FieldValue.arrayRemove([plant.id!])
      });

      // Handle notifications
      storageService.removeNotificationData(plant.id!);
      NotificationHelper.notificationData
          .removeWhere((data) => data['id'] == plant.id);

      if (_myGardenIds?.isEmpty == true || NotificationHelper.notificationData.isEmpty) {
        NotificationHelper.cancelDailyNotifications();
      } else {
        NotificationHelper.startDailyNotifications();
      }

      // Update cache instead of invalidating
      _myGardenPlants?.removeWhere((p) => p.id == plant.id);
    } catch (e) {
      _myGardenIds?.add(plant.id!);
      rethrow;
    }
  }

  @override
  Future<List<int>> getMyGardenIds() async {
    if (_myGardenIds == null) {
      return await _loadMyGardenIds();
    }
    return _myGardenIds!.toList();
  }

  Future<List<int>> _loadMyGardenIds() async {
    try {
      final doc = await _fireStore
          .collection('users')
          .doc(storageService.getId())
          .get();
      final ids = (doc["garden"] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList();
      _myGardenIds = ids.toSet();
      return ids;
    } catch (e) {
      _myGardenIds = <int>{};
      return [];
    }
  }

  Future<Either<String, List<PlantData>>> _loadPlants() async {
    try {
      if (_myGardenIds == null) {
        await _loadMyGardenIds();
      }

      if (_myGardenIds!.isEmpty) {
        _myGardenPlants = <PlantData>{};
        return right([]);
      }

      // Use batch read for better performance
      List<Future<DocumentSnapshot>> futures = _myGardenIds!.map((id) {
        return _fireStore.collection("plant").doc(id.toString()).get();
      }).toList();

      List<PlantData> plants = (await Future.wait(futures))
          .where((snapshot) => snapshot.exists)
          .map((snapshot) =>
              PlantData.fromJson(snapshot.data() as Map<String, dynamic>))
          .toList();

      _myGardenPlants = plants.toSet();
      return right(plants);
    } catch (e) {
      return left('Failed to load garden plants: ${e.toString()}');
    }
  }

  @override
  Future<Either<String, List<PlantData>>> getPlants() async {
    if (_myGardenPlants == null) {
      return _loadPlants();
    }
    return right(_myGardenPlants!.toList());
  }

  // Add method to clear cache when needed
  void clearCache() {
    _myGardenIds = null;
    _myGardenPlants = null;
  }
}
