// lib/features/home/screens/home_screen.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quickbite/core/models/restaurant_model.dart';
import 'package:quickbite/core/services/auth_service.dart';
import 'package:quickbite/core/services/firestore_service.dart';
import 'package:quickbite/features/cart/screens/cart_screen.dart';
import 'package:quickbite/features/home/widgets/restaurant_card.dart';
import 'package:quickbite/features/profile/screens/profile_screen.dart';
import 'package:quickbite/features/restaurant/screens/menu_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // --- ADDED UPLOADER FUNCTION ---
  Future<void> _uploadData(BuildContext context) async {
    final firestore = FirebaseFirestore.instance;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final String response = await rootBundle.loadString('assets/sample_data.json');
      final List<dynamic> data = json.decode(response);

      for (var restaurantData in data) {
        final restaurantDoc = await firestore.collection('restaurants').add({
          'name': restaurantData['name'],
          'cuisine': restaurantData['cuisine'],
          'rating': restaurantData['rating'],
          'imageUrl': restaurantData['imageUrl'],
        });

        final List<dynamic> menuData = restaurantData['menu'];
        for (var dishData in menuData) {
          await restaurantDoc.collection('menu').add({
            'name': dishData['name'],
            'description': dishData['description'],
            'price': dishData['price'],
            'imageUrl': dishData['imageUrl'],
          });
        }
      }
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data uploaded successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload data: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  // --- END OF UPLOADER FUNCTION ---

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurants'),
        // You can add your profile/cart icons back here if you wish
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for restaurants...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.getRestaurantsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                // --- UPDATED EMPTY STATE MESSAGE ---
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No restaurants found. Press the upload button to add data.'));
                }

                final allRestaurants = snapshot.data!.docs
                    .map((doc) => Restaurant.fromFirestore(doc))
                    .toList();

                final filteredRestaurants = _searchQuery.isEmpty
                    ? allRestaurants
                    : allRestaurants
                    .where((restaurant) => restaurant.name
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()))
                    .toList();

                if (filteredRestaurants.isEmpty) {
                  return const Center(child: Text('No restaurants match your search.'));
                }

                return ListView.builder(
                  itemCount: filteredRestaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = filteredRestaurants[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MenuScreen(restaurant: restaurant),
                          ),
                        );
                      },
                      child: RestaurantCard(restaurant: restaurant),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      // --- ADDED UPLOAD BUTTON ---
      floatingActionButton: FloatingActionButton(
        onPressed: () => _uploadData(context),
        tooltip: 'Upload Sample Data',
        backgroundColor: Colors.orange,
        child: const Icon(Icons.upload),
      ),
    );
  }
}