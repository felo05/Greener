import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:greener/feature/favorite/repository/favorite_repository.dart';
import 'package:greener/feature/my_garden/repository/my_garden_repository.dart';
import 'package:greener/feature/plant_collection/model/plant_collection.dart';
import 'package:greener/feature/plant_collection/repository/i_plant_care_repository.dart';
import 'package:greener/feature/plant_collection/repository/i_plant_collection_repository.dart';
import 'package:greener/feature/plant_collection/repository/plant_care_repository.dart';
import 'package:greener/feature/plant_details/repository/cached_plant_details_repository.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/plant_details/repository/plant_details_repository.dart';
import 'package:greener/feature/profile/repository/i_profile_repository.dart';
import 'package:greener/feature/profile/repository/profile_repository.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/repository/search_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/vertical_plant_card_list_repository.dart';

import '../../feature/authentication/repository/authentication_repository.dart';
import '../../feature/authentication/repository/authentication_repository_implementation.dart';
import '../services/ai_service/i_ai_service.dart';
import '../services/app_shortcuts_service/app_shortcuts_service.dart';
import '../services/connectivity_service/connectivity_service.dart';
import '../services/connectivity_service/i_connectivity_service.dart';
import '../services/crashlytics_service/crashlytics_service.dart';
import '../services/crashlytics_service/i_crashlytics_service.dart';
import '../services/force_update_service/force_update_service.dart';
import '../services/force_update_service/i_force_update_service.dart';
import '../services/api_service/i_api_service.dart';
import '../services/notification_service/i_notification_service.dart';
import '../services/storage_service/i_storage_service.dart';
import '../services/api_service/api_service.dart';
import '../services/ai_service/gemini_ai_service.dart';
import '../services/notification_service/notification_service.dart';
import '../services/storage_service/storage_service.dart';

final GetIt sl = GetIt.instance;

/// Registers all dependencies.
///
/// Everything is lazy, so SDK singletons (Firebase, Firebase AI) are only
/// resolved on first use — after `main()` has initialized them.
Future<void> setupServiceLocator() async {
  // Third-party SDKs
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);
  sl.registerLazySingleton<FirebaseCrashlytics>(
    () => FirebaseCrashlytics.instance,
  );
  sl.registerLazySingleton<FirebaseRemoteConfig>(
    () => FirebaseRemoteConfig.instance,
  );
  // Gemini via Firebase AI Logic: no API key in the app.
  sl.registerLazySingleton<FirebaseAI>(FirebaseAI.googleAI);
  sl.registerLazySingleton<FlutterLocalNotificationsPlugin>(
    FlutterLocalNotificationsPlugin.new,
  );

  // Core services
  sl.registerLazySingleton<IApiService>(
    () => ApiService(firestore: sl(), storage: sl()),
  );
  sl.registerLazySingleton<IStorageService>(() => StorageService.instance);
  sl.registerLazySingleton<AppShortcutsService>(
    () => AppShortcutsService(const QuickActions()),
  );
  sl.registerLazySingleton<IConnectivityService>(
    () => ConnectivityService(Connectivity()),
  );
  sl.registerLazySingleton<IAiService>(() => GeminiAiService(sl(), sl()));
  sl.registerLazySingleton<ICrashlyticsService>(() => CrashlyticsService(sl()));
  sl.registerLazySingleton<IForceUpdateService>(
    () => ForceUpdateService(sl(), sl()),
  );
  sl.registerLazySingleton<INotificationService>(
    () => NotificationService(sl(), sl(), sl()),
  );

  // Repositories
  sl.registerLazySingleton<IAuthenticationRepository>(
    () => AuthenticationRepository(
      storageService: sl(),
      notificationService: sl(),
      firebaseAuth: sl(),
      fireStore: sl(),
      apiService: sl(),
      googleSignIn: sl(),
      crashlytics: sl(),
    ),
  );
  sl.registerLazySingleton<IPlantCareRepository>(
    () => PlantCareRepository(
      firestore: sl(),
      aiService: sl(),
      crashlytics: sl(),
    ),
  );
  // Same interface for both lists, told apart by name.
  sl.registerLazySingleton<IPlantCollectionRepository>(
    () => FavoriteRepository(
      storageService: sl(),
      firestore: sl(),
      crashlytics: sl(),
    ),
    instanceName: PlantCollection.favorites.name,
  );
  sl.registerLazySingleton<IPlantCollectionRepository>(
    () => MyGardenRepository(
      storageService: sl(),
      firestore: sl(),
      crashlytics: sl(),
      plantCareRepository: sl(),
      notificationService: sl(),
    ),
    instanceName: PlantCollection.garden.name,
  );
  sl.registerLazySingleton<IProfileRepository>(
    () => ProfileRepository(
      storageService: sl(),
      fireStore: sl(),
      apiService: sl(),
      crashlytics: sl(),
    ),
  );
  sl.registerLazySingleton<IPlantDetailsRepository>(
    () => CachedPlantDetailsRepository(PlantDetailsRepository(sl(), sl())),
  );
  sl.registerLazySingleton<ISearchRepository>(
    () => SearchRepository(sl(), sl()),
  );
  sl.registerLazySingleton<IVerticalPlantCardListRepository>(
    () => VerticalPlantCardListRepository(sl(), sl()),
  );
}
