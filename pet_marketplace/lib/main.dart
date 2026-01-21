// Flutter core UI framework
import 'package:flutter/material.dart';

// Provider package for state management (sharing data between screens)
import 'package:provider/provider.dart';

// Package to read environment variables from .env file
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Pet model (represents data from backend)
import 'models/pet.dart';

// API service that handles HTTP requests
import 'services/api_service.dart';

// App screens (full pages)
import 'screens/home_screen.dart';
import 'screens/pet_list_screen.dart';
import 'screens/add_pet_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

// ADD THIS CLASS HERE (PetProvider)
class PetProvider with ChangeNotifier {
  List<Pet> _pets = [];
  bool _isLoading = false;

  List<Pet> get pets => _pets;
  bool get isLoading => _isLoading;

  void setPets(List<Pet> pets) {
    _pets = pets;
    notifyListeners();
  }

  void addPet(Pet pet) {
    _pets.insert(0, pet);
    notifyListeners();
  }

  void updatePetAvailability(String petId, bool isAvailable) {
    final index = _pets.indexWhere((pet) => pet.id == petId);
    if (index != -1) {
      _pets[index] = _pets[index].copyWith(isAvailable: isAvailable);
      notifyListeners();
    }
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiService(baseUrl: dotenv.get('API_URL', fallback: 'http://localhost:8000'))),
        ChangeNotifierProvider(create: (_) => PetProvider()), // Now PetProvider is defined
      ],
      child: MaterialApp(
        title: 'Pet Marketplace',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 1,
          ),
          // FIX THIS LINE: CardThemeData instead of CardTheme
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/pets': (context) => const PetListScreen(),
          '/add': (context) => const AddPetScreen(),
        },
      ),
    );
  }
}