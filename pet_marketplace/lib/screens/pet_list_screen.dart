// Flutter UI framework
import 'package:flutter/material.dart';

// Provider package for dependency injection (API service)
import 'package:provider/provider.dart';

// Pet data model
import 'package:pet_marketplace/models/pet.dart';

// API service to fetch pets from backend
import 'package:pet_marketplace/services/api_service.dart';

// Widget to display each pet as a card
import 'package:pet_marketplace/widgets/pet_card.dart';

// Screen to show full pet details
import 'package:pet_marketplace/screens/pet_detail_screen.dart';


// =====================
// MAIN SCREEN WIDGET
// =====================
class PetListScreen extends StatefulWidget {

  // Optional initial filter (used when coming from HomeScreen)
  final String? initialType;
  
  const PetListScreen({super.key, this.initialType});

  @override
  _PetListScreenState createState() => _PetListScreenState();
}


// =====================
// STATE CLASS
// =====================
class _PetListScreenState extends State<PetListScreen> {

  // List of pet type filters shown as chips
  final List<String> _petTypes = ['All', 'dog', 'cat', 'bird', 'fish', 'rabbit', 'hamster'];

  // Currently selected type filter
  String _selectedType = 'All';

  // Sorting option
  String _sortBy = 'newest';

  // Price filter range
  double _minPrice = 0;
  double _maxPrice = 10000;

  // Whether to show only available pets
  bool _availableOnly = true;
  
  // List of pets loaded from API
  final List<Pet> _pets = [];

  // Loading state
  bool _isLoading = true;

  // Error state
  bool _hasError = false;


  // =====================
  // INIT STATE
  // =====================
  @override
  void initState() {
    super.initState();

    // If this screen received an initial type (from HomeScreen),
    // use it as the selected filter
    if (widget.initialType != null && _petTypes.contains(widget.initialType)) {
      _selectedType = widget.initialType!;
    }

    // Load pets when screen opens
    _loadPets();
  }


  // =====================
  // LOAD PETS FROM API
  // =====================
  Future<void> _loadPets() async {

    // Show loading spinner and reset error
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Get ApiService instance from Provider
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Call backend API with filters
      final pets = await apiService.getPets(
        type: _selectedType == 'All' ? null : _selectedType,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        availableOnly: _availableOnly,
      );

      // Sort pets based on selected option
      if (_sortBy == 'price_low') {
        pets.sort((a, b) => a.price.compareTo(b.price));
      } else if (_sortBy == 'price_high') {
        pets.sort((a, b) => b.price.compareTo(a.price));
      } else {
        // newest first (by created date)
        pets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }

      // Update UI with new pets
      setState(() {
        _pets.clear();
        _pets.addAll(pets);
        _isLoading = false;
      });

    } catch (e) {
      // If error happens
      setState(() {
        _isLoading = false;
        _hasError = true;
      });

      // Show error message
      _showErrorSnackbar('Failed to load pets: $e');
    }
  }


  // =====================
  // ERROR MESSAGE
  // =====================
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }


  // =====================
  // FILTER DIALOG
  // =====================
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {

        // StatefulBuilder lets dialog update its own UI
        return StatefulBuilder(
          builder: (context, setState) {

            return AlertDialog(
              title: const Text('Filter Pets'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // -------- PRICE RANGE --------
                    const Text('Price Range', style: TextStyle(fontWeight: FontWeight.bold)),

                    RangeSlider(
                      values: RangeValues(_minPrice, _maxPrice),
                      min: 0,
                      max: 10000,
                      divisions: 20,

                      // Labels shown above slider
                      labels: RangeLabels(
                        '\$${_minPrice.toInt()}',
                        '\$${_maxPrice.toInt()}',
                      ),

                      // When slider moves
                      onChanged: (values) {
                        setState(() {
                          _minPrice = values.start;
                          _maxPrice = values.end;
                        });
                      },
                    ),

                    // Show numeric price range
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('\$${_minPrice.toInt()}'),
                        Text('\$${_maxPrice.toInt()}'),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // -------- SORT OPTION --------
                    const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold)),

                    DropdownButton<String>(
                      value: _sortBy,
                      isExpanded: true,

                      items: const [
                        DropdownMenuItem(value: 'newest', child: Text('Newest First')),
                        DropdownMenuItem(value: 'price_low', child: Text('Price: Low to High')),
                        DropdownMenuItem(value: 'price_high', child: Text('Price: High to Low')),
                      ],

                      onChanged: (value) {
                        setState(() {
                          _sortBy = value!;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // -------- AVAILABILITY --------
                    Row(
                      children: [
                        Checkbox(
                          value: _availableOnly,
                          onChanged: (value) {
                            setState(() {
                              _availableOnly = value!;
                            });
                          },
                        ),
                        const Text('Show only available pets'),
                      ],
                    ),
                  ],
                ),
              ),

              // -------- DIALOG BUTTONS --------
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _loadPets(); // reload with new filters
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  // =====================
  // UI BUILD
  // =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // -------- TOP BAR --------
      appBar: AppBar(
        title: const Text('Available Pets'),
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: _loadPets,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      // -------- MAIN BODY --------
      body: Column(
        children: [

          // -------- TYPE FILTER CHIPS --------
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _petTypes.length,
              itemBuilder: (context, index) {

                final type = _petTypes[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),

                  child: FilterChip(
                    label: Text(type),
                    selected: _selectedType == type,

                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type;
                      });
                      _loadPets();
                    },
                  ),
                );
              },
            ),
          ),
          
          // -------- RESULT COUNT --------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Text('${_pets.length} pets found',
                    style: const TextStyle(color: Colors.grey)),

                if (_selectedType != 'All')
                  Chip(
                    label: Text(_selectedType.toUpperCase()),
                    backgroundColor: Colors.blue[50],
                  ),
              ],
            ),
          ),
          
          // -------- PET LIST / STATES --------
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())

                : _hasError
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            const Text('Failed to load pets'),
                            TextButton(
                              onPressed: _loadPets,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )

                    : _pets.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.pets, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                const Text('No pets found'),
                                ElevatedButton(
                                  onPressed: _loadPets,
                                  child: const Text('Refresh'),
                                ),
                              ],
                            ),
                          )

                        : RefreshIndicator(
                            onRefresh: _loadPets,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: _pets.length,

                              itemBuilder: (context, index) {
                                final pet = _pets[index];

                                return PetCard(
                                  pet: pet,

                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PetDetailScreen(pet: pet),
                                      ),
                                    ).then((_) => _loadPets());
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),

      // -------- ADD PET BUTTON --------
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add').then((_) => _loadPets());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
