// Import Flutter material design package for UI components
import 'package:flutter/material.dart';
// Import cached network image package for efficient image loading
import 'package:cached_network_image/cached_network_image.dart';
// Import our custom Pet model class
import 'package:pet_marketplace/models/pet.dart';
// Import intl package for date formatting
import 'package:intl/intl.dart';

// Define a PetCard widget that displays pet information
// StatelessWidget because this card doesn't change its own state
class PetCard extends StatelessWidget {
  // Final variables - cannot be changed after initialization
  final Pet pet;            // The pet data to display
  final VoidCallback onTap; // Function to call when card is tapped

  // Constructor with required parameters
  const PetCard({
    super.key,  // Pass widget key to parent (important for widget identification)
    required this.pet,    // Must provide a Pet object
    required this.onTap,  // Must provide a tap handler function
  });

  // Build method - creates the widget's visual representation
  @override
  Widget build(BuildContext context) {
    // Create a date formatter to display dates nicely (e.g., "Jan 20, 2024")
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    // Return a Card widget (Material Design card with shadow)
    return Card(
      margin: const EdgeInsets.only(bottom: 12), // Space below each card
      child: InkWell(
        // InkWell provides Material Design ripple effect on tap
        onTap: onTap, // When tapped, call the provided onTap function
        borderRadius: BorderRadius.circular(12), // Rounded corners for ripple effect
        child: Padding(
          padding: const EdgeInsets.all(12), // Space inside card
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start, // Align items to top
            children: [
              // ---------- LEFT SIDE: PET IMAGE ----------
              ClipRRect(
                borderRadius: BorderRadius.circular(8), // Rounded corners for image
                child: Container(
                  width: 100,  // Fixed width for image container
                  height: 100, // Fixed height for image container
                  // Background color based on pet type with low opacity
                  color: pet.typeColor.withOpacity(0.1),
                  child: pet.imageUrl != null && pet.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          // Use cached network image if URL exists
                          imageUrl: pet.imageUrl!, // The image URL from pet data
                          fit: BoxFit.cover, // Cover the container completely
                          placeholder: (context, url) => Center(
                            // Show loading indicator while image loads
                            child: CircularProgressIndicator(
                              color: pet.typeColor, // Color matches pet type
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            // Show icon if image fails to load
                            child: Icon(
                              Icons.pets, // Pet icon
                              size: 40,   // Icon size
                              color: pet.typeColor, // Color matches pet type
                            ),
                          ),
                        )
                      : Center(
                          // If no image URL, show pet icon
                          child: Icon(
                            Icons.pets, // Pet icon
                            size: 40,   // Icon size
                            color: pet.typeColor, // Color matches pet type
                          ),
                        ),
                ),
              ),
              
              // Spacing between image and text
              const SizedBox(width: 16),
              
              // ---------- RIGHT SIDE: PET DETAILS ----------
              // Expanded makes this widget take remaining horizontal space
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Left-align text
                  children: [
                    // ---------- ROW 1: NAME AND STATUS ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space between name and status
                      children: [
                        // Pet name - takes most of the space
                        Expanded(
                          child: Text(
                            pet.name, // Pet's name from pet object
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              overflow: TextOverflow.ellipsis, // Show "..." if too long
                            ),
                          ),
                        ),
                        // Show "SOLD" badge if pet is not available
                        if (!pet.isAvailable)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // Left/right padding
                              vertical: 2,   // Top/bottom padding
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red[50], // Light red background
                              borderRadius: BorderRadius.circular(4), // Slightly rounded corners
                            ),
                            child: Text(
                              'SOLD', // Text to display
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[700], // Dark red text
                              ),
                            ),
                          ),
                      ],
                    ),
                    
                    // Small vertical spacing
                    const SizedBox(height: 4),
                    
                    // ---------- ROW 2: TYPE AND BREED ----------
                    Row(
                      children: [
                        // Pet type chip/badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            // Background color based on pet type with 20% opacity
                            color: pet.typeColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            pet.type.toUpperCase(), // Show type in uppercase (e.g., "DOG")
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: pet.typeColor, // Text color matches pet type
                            ),
                          ),
                        ),
                        // Space between type and breed
                        const SizedBox(width: 8),
                        // Pet breed text
                        Expanded(
                          child: Text(
                            pet.breed, // Pet's breed
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600], // Grey text color
                              overflow: TextOverflow.ellipsis, // "..." if too long
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    // Medium vertical spacing
                    const SizedBox(height: 8),
                    
                    // ---------- ROW 3: AGE AND DATE ADDED ----------
                    Row(
                      children: [
                        // Age icon
                        Icon(
                          Icons.cake, // Birthday cake icon for age
                          size: 14,   // Small icon
                          color: Colors.grey[500], // Grey color
                        ),
                        // Small space after icon
                        const SizedBox(width: 4),
                        // Age text (e.g., "2 years old")
                        Text(
                          pet.ageText, // Comes from pet.ageText getter
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        // Larger space between age and date
                        const SizedBox(width: 16),
                        // Calendar icon for date added
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        // Small space after icon
                        const SizedBox(width: 4),
                        // Formatted date (e.g., "Jan 20, 2024")
                        Text(
                          dateFormat.format(pet.createdAt), // Format the DateTime
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    
                    // Medium vertical spacing
                    const SizedBox(height: 8),
                    
                    // ---------- ROW 4: PRICE AND SELLER ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Price on left, seller on right
                      children: [
                        // Price text (e.g., "$299.99")
                        Text(
                          pet.formattedPrice, // Comes from pet.formattedPrice getter
                          style: const TextStyle(
                            fontSize: 20,           // Larger font for price
                            fontWeight: FontWeight.bold,
                            color: Colors.green,    // Green for money
                          ),
                        ),
                        // Seller info
                        Text(
                          'By ${pet.sellerId}', // e.g., "By demo_user"
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500], // Light grey
                            fontStyle: FontStyle.italic, // Italic text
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
      ),
    );
  }
}