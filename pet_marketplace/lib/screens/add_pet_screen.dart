// Import necessary Flutter and Dart packages
import 'package:pet_marketplace/main.dart'; // This imports PetProvider
import 'package:flutter/material.dart';      // Core Flutter UI components
import 'package:provider/provider.dart';     // State management package
import 'package:pet_marketplace/models/pet.dart';    // Our Pet data model
import 'package:pet_marketplace/services/api_service.dart';  // API communication

// Define a StatefulWidget for the Add Pet screen
// StatefulWidget is used because this screen has form fields that change
class AddPetScreen extends StatefulWidget {
  // Constructor with super.key to pass the widget's key to parent
  const AddPetScreen({super.key});

  // Override createState() to create the mutable state for this widget
  @override
  _AddPetScreenState createState() => _AddPetScreenState();
}

// State class for AddPetScreen - holds mutable data for the form
class _AddPetScreenState extends State<AddPetScreen> {
  // GlobalKey for the Form widget - helps with form validation and state management
  final _formKey = GlobalKey<FormState>();
  
  // List of valid pet types (matches backend validation)
  final _petTypes = ['dog', 'cat', 'bird', 'fish', 'rabbit', 'hamster'];
  
  // Form field variables - store user input
  String _name = '';          // Pet name
  String _type = 'dog';       // Default pet type
  String _breed = '';         // Pet breed (optional)
  int _age = 1;               // Default age
  double _price = 0;          // Price
  String _description = '';   // Description
  String _imageUrl = '';      // Optional image URL
  
  // Boolean flag to track if form is currently submitting
  bool _isSubmitting = false;

  // Async function to handle form submission
  Future<void> _submitForm() async {
    // First, validate all form fields using the form's validator functions
    // If any field fails validation, exit the function early
    if (!_formKey.currentState!.validate()) return;
    
    // If validation passes, save all form field values to our variables
    _formKey.currentState!.save();
    
    // Set loading state to true to show progress indicator
    setState(() => _isSubmitting = true);
    
    // Try-catch block for error handling during API call
    try {
      // Create a Pet object from the form data
      final pet = Pet(
        id: '', // Empty string - backend will generate the actual ID
        name: _name,
        type: _type,
        breed: _breed.isNotEmpty ? _breed : 'Mixed', // Default to 'Mixed' if breed is empty
        age: _age,
        price: _price,
        description: _description,
        imageUrl: _imageUrl.isNotEmpty ? _imageUrl : null, // Null if no URL provided
        createdAt: DateTime.now(), // Current date/time
        sellerId: 'demo_user', // Hardcoded for demo (in real app, get from auth)
        isAvailable: true, // New pets are always available
      );
      
      // Get the API service instance from Provider
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      // Call API to create the pet and wait for response
      final createdPet = await apiService.createPet(pet);
      
      // Get the PetProvider to update the app-wide state
      final petProvider = Provider.of<PetProvider>(context, listen: false);
      
      // Add the newly created pet to the global list
      petProvider.addPet(createdPet);
      
      // Show success message using a SnackBar (temporary notification)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${createdPet.name} added successfully!'),
          backgroundColor: Colors.green, // Green for success
        ),
      );
      
      // Navigate back to previous screen (pops current screen off stack)
      Navigator.pop(context);
      
    } catch (e) {
      // If any error occurs during API call or processing
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add pet: $e'),
          backgroundColor: Colors.red, // Red for error
        ),
      );
    } finally {
      // This block runs whether try succeeds or catch executes
      // Reset loading state to false
      setState(() => _isSubmitting = false);
    }
  }

  // Build method - creates the widget tree for this screen
  @override
  Widget build(BuildContext context) {
    // Scaffold provides basic app structure (AppBar, Body, etc.)
    return Scaffold(
      // AppBar at top of screen
      appBar: AppBar(
        title: const Text('Add New Pet'), // Screen title
        actions: [
          // Save button in AppBar (alternative to form submit button)
          IconButton(
            onPressed: _isSubmitting ? null : _submitForm, // Disable if submitting
            icon: const Icon(Icons.save), // Save icon
          ),
        ],
      ),
      
      // Body of the screen
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator()) // Show loading spinner when submitting
          : SingleChildScrollView( // Make content scrollable
              padding: const EdgeInsets.all(20), // Add padding around content
              child: Form(
                key: _formKey, // Connect the GlobalKey to this Form
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Align children to left
                  children: [
                    // Screen title
                    const Text(
                      'Pet Information',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    // Small spacing between title and subtitle
                    const SizedBox(height: 8),
                    
                    // Subtitle/instructions
                    Text(
                      'Fill in the details about the pet you want to sell',
                      style: TextStyle(color: Colors.grey[600]), // Grey color for subtitle
                    ),
                    
                    // Larger spacing before form fields
                    const SizedBox(height: 32),
                    
                    // ---------- NAME FIELD ----------
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Pet Name *', // Asterisk indicates required field
                        border: OutlineInputBorder(), // Box border around field
                        prefixIcon: Icon(Icons.pets), // Icon before text field
                      ),
                      // Validation function - called when form validates
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a name'; // Error if empty
                        }
                        if (value.length > 100) {
                          return 'Name too long (max 100 chars)'; // Error if too long
                        }
                        return null; // Return null if validation passes
                      },
                      // Called when form saves - stores value in _name variable
                      onSaved: (value) => _name = value!.trim(), // Trim whitespace
                    ),
                    
                    // Spacing between form fields
                    const SizedBox(height: 20),
                    
                    // ---------- TYPE DROPDOWN FIELD ----------
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Pet Type *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      value: _type, // Current selected value
                      // Create dropdown items from petTypes list
                      items: _petTypes.map((type) {
                        return DropdownMenuItem(
                          value: type, // Value stored when selected
                          child: Text(type.toUpperCase()), // Display text (uppercase)
                        );
                      }).toList(), // Convert map result to List
                      // Called when user selects new value
                      onChanged: (value) => setState(() => _type = value!),
                      // Called when form saves
                      onSaved: (value) => _type = value!,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- BREED FIELD ----------
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Breed (optional)', // Optional field
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag), // Flag icon
                        hintText: 'e.g., Golden Retriever, Siamese', // Example text
                      ),
                      // onSaved called when form saves
                      onSaved: (value) => _breed = value?.trim() ?? '', // Default to empty string
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- AGE AND PRICE ROW ----------
                    // Put Age and Price side by side
                    Row(
                      children: [
                        // Age field - takes half the width
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Age (years) *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.cake), // Birthday cake icon
                            ),
                            keyboardType: TextInputType.number, // Show number keyboard
                            initialValue: '1', // Default value
                            validator: (value) {
                              // Try to parse input as integer
                              final age = int.tryParse(value ?? '');
                              // Check if valid number and within range
                              if (age == null || age < 0 || age > 30) {
                                return 'Age must be 0-30';
                              }
                              return null;
                            },
                            onSaved: (value) => _age = int.parse(value!), // Parse to int
                          ),
                        ),
                        
                        // Space between the two fields
                        const SizedBox(width: 20),
                        
                        // Price field - takes other half of width
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Price (\$) *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money), // Dollar icon
                            ),
                            keyboardType: TextInputType.number, // Number keyboard
                            validator: (value) {
                              // Try to parse as double
                              final price = double.tryParse(value ?? '');
                              // Check if valid and within range
                              if (price == null || price <= 0 || price > 10000) {
                                return 'Price must be 0-10000';
                              }
                              return null;
                            },
                            onSaved: (value) => _price = double.parse(value!), // Parse to double
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- DESCRIPTION FIELD ----------
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true, // Better label positioning
                      ),
                      maxLines: 4, // Allow 4 lines of text
                      maxLength: 500, // Maximum 500 characters
                      onSaved: (value) => _description = value?.trim() ?? '',
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- IMAGE URL FIELD ----------
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Image URL (optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.image),
                        hintText: 'https://example.com/pet.jpg', // Example format
                      ),
                      onSaved: (value) => _imageUrl = value?.trim() ?? '',
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ---------- TIPS CARD ----------
                    // Helpful information for users
                    Card(
                      color: Colors.blue[50], // Light blue background
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '💡 Form Tips', // Bulb emoji
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '• All fields with * are required\n'
                              '• Age must be between 0 and 30\n'
                              '• Price must be between 0 and 10000\n'
                              '• Image URL should be a valid image link',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- SUBMIT BUTTON ----------
                    SizedBox(
                      width: double.infinity, // Make button full width
                      child: ElevatedButton.icon(
                        onPressed: _submitForm, // Call submit function when pressed
                        icon: const Icon(Icons.save),
                        label: const Text(
                          'Add Pet to Marketplace',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16), // Tall button
                          backgroundColor: Colors.green, // Green color for primary action
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // ---------- CLEAR FORM BUTTON ----------
                    SizedBox(
                      width: double.infinity, // Full width
                      child: OutlinedButton(
                        onPressed: () {
                          // Reset form to initial state
                          _formKey.currentState?.reset();
                          // Manually reset dropdown to default
                          setState(() {
                            _type = 'dog';
                          });
                        },
                        child: const Text('Clear Form'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}