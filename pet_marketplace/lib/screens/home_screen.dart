import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pet_marketplace/models/pet.dart';
import 'package:pet_marketplace/services/api_service.dart';
import 'package:pet_marketplace/screens/pet_list_screen.dart';
import 'package:pet_marketplace/screens/add_pet_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final stats = await apiService.getStats();
      print('Stats loaded: $stats');
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading stats: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load stats: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Marketplace'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Welcome Card
                        Card(
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Welcome to Pet Marketplace!',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Find your perfect pet companion',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 2. Marketplace Stats
                        const Text(
                          'Marketplace Stats',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Simple 2x2 Grid
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSimpleStatCard(
                                    'Total Pets',
                                    _stats?['total_pets']?.toString() ?? '0',
                                    Colors.blue,
                                    Icons.pets,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSimpleStatCard(
                                    'Available',
                                    _stats?['available_pets']?.toString() ?? '0',
                                    Colors.green,
                                    Icons.check_circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSimpleStatCard(
                                    'Avg Price',
                                    _stats?['average_price'] != null
                                        ? '\$${(_stats!['average_price'] as num).toStringAsFixed(2)}'
                                        : '\$0.00',
                                    Colors.orange,
                                    Icons.attach_money,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSimpleStatCard(
                                    'Pet Types',
                                    _stats?['pets_by_type']?.length?.toString() ?? '0',
                                    Colors.purple,
                                    Icons.category,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // 3. Quick Actions
                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/pets');
                                },
                                icon: const Icon(Icons.search),
                                label: const Text('Browse Pets'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/add')
                                      .then((_) => _loadStats());
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add Pet'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // 4. Popular Pet Types - FIXED VERSION
                        const Text(
                          'Popular Pet Types',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Fixed height container with horizontal scroll
                        SizedBox(
                          height: 90, // Fixed height to prevent overflow
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                const SizedBox(width: 4),
                                _buildFixedPetCard('🐶', 'Dogs'),
                                _buildFixedPetCard('🐱', 'Cats'),
                                _buildFixedPetCard('🐦', 'Birds'),
                                _buildFixedPetCard('🐟', 'Fish'),
                                _buildFixedPetCard('🐰', 'Rabbits'),
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 5. Debug Info
                        Card(
                          color: Colors.yellow[50],
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '📊 Debug Info',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Total pets: ${_stats?['total_pets'] ?? "null"}'),
                                Text('Available: ${_stats?['available_pets'] ?? "null"}'),
                                Text('Avg price: ${_stats?['average_price'] ?? "null"}'),
                                Text('Pet types count: ${_stats?['pets_by_type']?.length ?? "null"}'),
                              ],
                            ),
                          ),
                        ),

                        // Bottom padding
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add').then((_) => _loadStats());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Simple Stat Card
  Widget _buildSimpleStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED Pet Card - NO OVERFLOW
  Widget _buildFixedPetCard(String emoji, String type) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 70, // Fixed width
      child: Column(
        mainAxisSize: MainAxisSize.min, // Important: Takes minimum space
        children: [
          // Emoji container with fixed size
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Text label
          Text(
            type,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}