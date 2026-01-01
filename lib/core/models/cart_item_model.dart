// lib/core/models/cart_item_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  final String id;
  final String dishId;
  final String name;
  final double price;
  final int quantity;

  CartItem({
    required this.id,
    required this.dishId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory CartItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return CartItem(
      id: doc.id,
      dishId: data['dishId'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      quantity: data['quantity'] ?? 0,
    );
  }
}