// lib/features/checkout/screens/checkout_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:quickbite/core/services/firestore_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _addressController = TextEditingController();

  // Function to show the final "Order Placed" confirmation
  void _showOrderConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thank You!'),
        content: const Text('Your order has been placed successfully.'),
        actions: [
          TextButton(
            // AFTER
            // AFTER
            onPressed: () async { // Make the function async
              // First, clear the cart from the database
              await _firestoreService.clearCart();

              // Then, navigate back to the home screen
              if (mounted) { // A good practice check
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _firestoreService.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load user data.'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final savedAddress = userData['address'] ?? '';

          // SCENARIO 1: Address is empty, show a form
          if (savedAddress.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Please enter your delivery address:', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Full Address',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_addressController.text.isNotEmpty) {
                        // Save the new address first
                        await _firestoreService.updateUserData({'address': _addressController.text});
                        // Then, place the order
                        await _firestoreService.placeOrder();
                        _showOrderConfirmation();
                      }
                    },
                    child: const Text('Save Address & Place Order'),
                  ),
                ],
              ),
            );
          }
          // SCENARIO 2: Address exists, show for confirmation
          else {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Deliver to:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(savedAddress, style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      // Navigate to profile to edit address
                      // This is an improvement you can add later
                    },
                    child: const Text('Change Address in Profile'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () async {
                      // Just place the order
                      await _firestoreService.placeOrder();
                      _showOrderConfirmation();
                    },
                    child: const Text('Deliver Here & Place Order'),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}