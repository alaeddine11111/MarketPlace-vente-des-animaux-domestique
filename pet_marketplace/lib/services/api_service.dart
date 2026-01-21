// Used to convert between JSON string and Dart objects
import 'dart:convert';

// HTTP package for making API requests
import 'package:http/http.dart' as http;

// Pet model to convert JSON into Pet objects
import 'package:pet_marketplace/models/pet.dart';


// Service class responsible for ALL API communication
class ApiService {

  // Base URL of backend (example: http://127.0.0.1:8000)
  final String baseUrl;

  // HTTP client (kept alive for multiple requests)
  final http.Client client = http.Client();

  // Constructor
  ApiService({required this.baseUrl});


  // ========================
  // GET ALL PETS (with filters)
  // ========================
  Future<List<Pet>> getPets({
    String? type,           // optional filter: dog, cat, etc
    double? minPrice,       // optional filter
    double? maxPrice,       // optional filter
    bool availableOnly = true, // show only available pets
  }) async {
    try {
      // Build query parameters for URL
      final params = <String, String>{
        'available_only': availableOnly.toString(),
      };

      // Add type filter if provided
      if (type != null && type.isNotEmpty) {
        params['type'] = type;
      }

      // Add minimum price filter
      if (minPrice != null) {
        params['min_price'] = minPrice.toString();
      }

      // Add maximum price filter
      if (maxPrice != null) {
        params['max_price'] = maxPrice.toString();
      }

      // Build full URL with query parameters
      final uri =
          Uri.parse('$baseUrl/api/pets').replace(queryParameters: params);

      // Send GET request
      final response = await client.get(uri);

      // If request succeeded
      if (response.statusCode == 200) {

        // Decode JSON array
        final List<dynamic> data = json.decode(response.body);

        // Convert each JSON object into Pet model
        return data.map((json) => Pet.fromJson(json)).toList();
      } else {
        // If backend returned error code
        throw Exception('Failed to load pets: ${response.statusCode}');
      }
    } catch (e) {
      // Network or parsing error
      print('Error in getPets: $e');
      throw Exception('Network error: $e');
    }
  }


  // ========================
  // GET PET BY ID
  // ========================
  Future<Pet> getPetById(String id) async {
    try {
      final response =
          await client.get(Uri.parse('$baseUrl/api/pets/$id'));

      if (response.statusCode == 200) {
        // Convert JSON into Pet object
        return Pet.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Pet not found');
      } else {
        throw Exception('Failed to load pet: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getPetById: $e');
      rethrow; // send error to UI
    }
  }


  // ========================
  // CREATE NEW PET
  // ========================
  Future<Pet> createPet(Pet pet) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/pets'),

        // Tell backend we send JSON
        headers: {'Content-Type': 'application/json'},

        // Convert Pet object to JSON
        body: json.encode(pet.toJson()),
      );

      if (response.statusCode == 201) {
        // Backend returns created pet
        return Pet.fromJson(json.decode(response.body));
      } else {
        // Try to read backend error message
        final error = json.decode(response.body);
        throw Exception(error['detail'] ?? 'Failed to create pet');
      }
    } catch (e) {
      print('Error in createPet: $e');
      throw Exception('Failed to create pet: $e');
    }
  }


  // ========================
  // GET STATISTICS
  // ========================
  Future<Map<String, dynamic>> getStats() async {
    try {
      final response =
          await client.get(Uri.parse('$baseUrl/api/stats'));

      if (response.statusCode == 200) {
        // Return raw JSON as map
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get stats: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getStats: $e');
      throw Exception('Failed to get stats: $e');
    }
  }


  // ========================
  // MARK PET AS UNAVAILABLE (DELETE)
  // ========================
  Future<void> markAsUnavailable(String petId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/pets/$petId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update pet status');
      }
    } catch (e) {
      print('Error in markAsUnavailable: $e');
      rethrow;
    }
  }


  // ========================
  // UPDATE PET INFO
  // ========================
  Future<void> updatePet(String petId, Pet pet) async {
    try {
      final response = await client.put(
        Uri.parse('$baseUrl/api/pets/$petId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pet.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update pet');
      }
    } catch (e) {
      print('Error in updatePet: $e');
      rethrow;
    }
  }
}
