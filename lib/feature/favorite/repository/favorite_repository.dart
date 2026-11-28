import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/interface/i_storage_service.dart';
import 'i_favorite_repository.dart';

class FavoriteRepository implements IFavoriteRepository {
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;
  Set<int>? _favoriteIds;
  Set<PlantData>? _favoritePlants;
  final IStorageService storageService;

  FavoriteRepository(this.storageService);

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
      // Return default values if AI fails
      return {
        "sunlight_duration": 6,
        "average_watering_period": {"value": 2, "unit": "times per week"}
      };
    }
    return null;
  }

  @override
  Future<void> addFavorite(PlantData plant) async {
    try {
      _favoriteIds ??= <int>{};
      _favoriteIds!.add(plant.id!);

      if (!(await _checkPlantInFirebase(plant))) {
        final notificationData = await _getPlantNotificationData(plant);
        if (notificationData != null) {
          plant.notification = notificationData;
        }
        _addPlantInFirebase(plant);
      }

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "favorite": FieldValue.arrayUnion([plant.id!])
      });

      // Update cache instead of invalidating
      _favoritePlants?.add(plant);
    } catch (e) {
      _favoriteIds?.remove(plant.id!);
      rethrow;
    }
  }

  @override
  Future<void> removeFavorite(PlantData plant) async {
    try {
      _favoriteIds?.remove(plant.id!);
      await _fireStore.collection('users').doc(storageService.getId()).update({
        "favorite": FieldValue.arrayRemove([plant.id!])
      });

      // Update cache instead of invalidating
      _favoritePlants?.removeWhere((p) => p.id == plant.id);
    } catch (e) {
      _favoriteIds?.add(plant.id!);
      rethrow;
    }
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    if (_favoriteIds == null) {
      return await _loadFavoriteIds();
    }
    return _favoriteIds!.toList();
  }

  Future<List<int>> _loadFavoriteIds() async {
    try {
      final doc = await _fireStore
          .collection('users')
          .doc(storageService.getId())
          .get();
      final ids = (doc["favorite"] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList();
      _favoriteIds = ids.toSet();
      return ids;
    } catch (e) {
      _favoriteIds = <int>{};
      return [];
    }
  }

  Future<Either<String, List<PlantData>>> _loadFavorites() async {
    try {
      if (_favoriteIds == null) {
        await _loadFavoriteIds();
      }

      if (_favoriteIds!.isEmpty) {
        _favoritePlants = <PlantData>{};
        return right([]);
      }

      // Use batch read for better performance
       _fireStore.batch();
      List<Future<DocumentSnapshot>> futures = _favoriteIds!.map((id) {
        return _fireStore.collection("plant").doc(id.toString()).get();
      }).toList();

      List<PlantData> plants = (await Future.wait(futures))
          .where((snapshot) => snapshot.exists)
          .map((snapshot) =>
              PlantData.fromJson(snapshot.data() as Map<String, dynamic>))
          .toList();

      _favoritePlants = plants.toSet();
      return right(plants);
    } catch (e) {
      return left('Failed to load favorites: ${e.toString()}');
    }
  }

  @override
  Future<Either<String, List<PlantData>>> getFavorites() async {
    if (_favoritePlants == null) {
      return _loadFavorites();
    }
    return right(_favoritePlants!.toList());
  }

  // Add method to clear cache when needed
  void clearCache() {
    _favoriteIds = null;
    _favoritePlants = null;
  }
}
