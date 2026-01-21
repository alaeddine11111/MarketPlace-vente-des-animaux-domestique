import 'package:pet_marketplace/main.dart'; // This imports PetProvider
// Flutter UI framework
import 'package:flutter/material.dart';

// Provider package to access ApiService and PetProvider
import 'package:provider/provider.dart';

// Pet data model
import 'package:pet_marketplace/models/pet.dart';

// API service to update pet status
import 'package:pet_marketplace/services/api_service.dart';

// Package to load and cache images from internet
import 'package:cached_network_image/cached_network_image.dart';


// =====================
// DETAIL SCREEN WIDGET
// =====================
class PetDetailScreen extends StatelessWidget {

  // Pet object passed from previous screen
  final Pet pet;

  // Constructor requires a Pet object
  const PetDetailScreen({super.key, required this.pet});


  // =====================
  // CONFIRM DELETE DIALOG
  // =====================
  void _showDeleteDialog(BuildContext context) {

    // Show popup dialog
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(

          // Dialog title
          title: const Text('Mark as Unavailable'),

          // Dialog message
          content: Text('Are you sure you want to mark "${pet.name}" as unavailable?'),

          // Buttons at bottom of dialog
          actions: [

            // Cancel button
            TextButton(
              onPressed: () => Navigator.pop(context), // close dialog
              child: const Text('Cancel'),
            ),

            // Confirm button
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);              // close dialog
                await _markAsUnavailable(context);   // update pet status
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }


  // =====================
  // MARK PET UNAVAILABLE
  // =====================
  Future<void> _markAsUnavailable(BuildContext context) async {
    try {

      // Get ApiService from Provider
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Call backend DELETE endpoint
      await apiService.markAsUnavailable(pet.id);
      
      // Get PetProvider to update local UI state
      final petProvider = Provider.of<PetProvider>(context, listen: false);

      // Update pet availability in provider
      petProvider.updatePetAvailability(pet.id, false);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${pet.name} marked as unavailable'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Go back to previous screen
      Navigator.pop(context);

    } catch (e) {

      // Show error if something failed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  // =====================
  // BUILD UI
  // =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // -------- TOP BAR --------
      appBar: AppBar(
        title: Text(pet.name), // pet name as title

        actions: [
          IconButton(
            onPressed: () => _showDeleteDialog(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),

      // -------- MAIN BODY --------
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // =====================
            // PET IMAGE SECTION
            // =====================
            SizedBox(
              height: 300,
              width: double.infinity,

              // If pet has image URL → load from internet
              child: pet.imageUrl != null && pet.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: pet.imageUrl!,
                      fit: BoxFit.cover,

                      // Loading spinner while image loads
                      placeholder: (context, url) => Center(
                        child: CircularProgressIndicator(color: pet.typeColor),
                      ),

                      // If image fails to load
                      errorWidget: (context, url, error) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pets, size: 100, color: pet.typeColor),
                            const SizedBox(height: 16),
                            Text(
                              'No image available',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    )

                  // If no image URL exists
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pets, size: 100, color: pet.typeColor),
                          const SizedBox(height: 16),
                          Text(
                            'No image available',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
            ),
            

            // =====================
            // PET INFO SECTION
            // =====================
            Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // -------- NAME + PRICE --------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      // Pet name
                      Text(
                        pet.name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // Price chip
                      Chip(
                        label: Text(
                          pet.formattedPrice,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: pet.typeColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // -------- TYPE + BREED --------
                  Row(
                    children: [
                      Chip(
                        label: Text(pet.type.toUpperCase()),
                        backgroundColor: pet.typeColor.withOpacity(0.2),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(pet.breed),
                        backgroundColor: Colors.grey[200],
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // -------- INFO GRID --------
                  GridView.count(
                    shrinkWrap: true,                     // fit inside scroll
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,                    // two columns
                    childAspectRatio: 3,                  // width/height ratio

                    children: [

                      _buildInfoItem('Age', pet.ageText),

                      _buildInfoItem('Seller', pet.sellerId),

                      _buildInfoItem(
                        'Status',
                        pet.isAvailable ? 'Available' : 'Sold',
                        color: pet.isAvailable ? Colors.green : Colors.red,
                      ),

                      _buildInfoItem(
                        'Added',
                        '${DateTime.now().difference(pet.createdAt).inDays} days ago',
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // -------- DESCRIPTION --------
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      pet.description.isNotEmpty
                          ? pet.description
                          : 'No description provided.',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // -------- ACTION BUTTONS --------
                  Row(
                    children: [

                      // Contact seller button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Contacting ${pet.sellerId} about ${pet.name}...'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.message),
                          label: const Text('Contact Seller'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: pet.isAvailable ? Colors.blue : Colors.grey,
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Reserve button only if available
                      if (pet.isAvailable)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Reserved ${pet.name}! Check your messages.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text('Reserve'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  // =====================
  // INFO ITEM WIDGET
  // =====================
  Widget _buildInfoItem(String label, String value, {Color? color}) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Label text (small and grey)
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),

        const SizedBox(height: 4),

        // Value text (bold)
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
