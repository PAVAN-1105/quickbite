// lib/core/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quickbite/core/models/dish_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get a stream of all restaurants
  Stream<QuerySnapshot> getRestaurantsStream() {
    return _db.collection('restaurants').snapshots();
  }

  // Get a stream of menu items for a specific restaurant
  Stream<QuerySnapshot> getMenuStream(String restaurantId) {
    return _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .snapshots();
  }

  // --- ADD THIS NEW FUNCTION ---
  // Add a dish to the current user's cart
  Future<void> addToCart(Dish dish) async {
    // Get the current user's ID
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("Authentication Error: User not logged in.");
    }

    // Get a reference to the user's cart sub-collection
    final cartCollection = _db.collection('users').doc(user.uid).collection('cart');

    // Check if the dish already exists in the cart
    final querySnapshot = await cartCollection.where('dishId', isEqualTo: dish.id).limit(1).get();

    if (querySnapshot.docs.isNotEmpty) {
      // If it exists, update the quantity by 1
      final doc = querySnapshot.docs.first;
      int newQuantity = doc.data()['quantity'] + 1;
      await doc.reference.update({'quantity': newQuantity});
    } else {
      // If it doesn't exist, add it as a new document with quantity 1
      await cartCollection.add({
        'dishId': dish.id,
        'name': dish.name,
        'price': dish.price,
        'quantity': 1,
      });
    }
  }
  // In lib/core/services/firestore_service.dart, add these functions

// GET CART ITEMS stream for the current user
  Stream<QuerySnapshot> getCartStream() {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }
    return _db.collection('users').doc(user.uid).collection('cart').snapshots();
  }

// UPDATE CART ITEM quantity
  Future<void> updateCartItemQuantity(String cartItemId, int newQuantity) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    if (newQuantity > 0) {
      await _db.collection('users').doc(user.uid).collection('cart').doc(cartItemId).update({'quantity': newQuantity});
    } else {
      // If quantity is 0 or less, remove the item
      await removeFromCart(cartItemId);
    }
  }

// REMOVE ITEM from cart
  Future<void> removeFromCart(String cartItemId) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    await _db.collection('users').doc(user.uid).collection('cart').doc(cartItemId).delete();
  }
  Future<void> createUserDocument(User user) async {
    await _db.collection('users').doc(user.uid).set({
      'email': user.email,
      'name': 'New User', // Default name, can be changed later
      'address': '',     // Default empty address
      // You can add more fields here, like 'createdAt'
    });
  }

// GET the current user's data from Firestore
  Future<DocumentSnapshot> getCurrentUserData() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }
    return await _db.collection('users').doc(user.uid).get();
  }
  // In lib/core/services/firestore_service.dart

// Add this new function to the class
  Future<void> updateUserData(Map<String, dynamic> data) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }
    // Use the 'update' method to change specific fields in the document
    await _db.collection('users').doc(user.uid).update(data);
  }
  // In lib/core/services/firestore_service.dart, add this new function

// CLEAR all items from the user's cart after an order
  Future<void> clearCart() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final cartCollection = _db.collection('users').doc(user.uid).collection('cart');
    final snapshots = await cartCollection.get();

    // Create a batch to delete all documents at once
    final batch = _db.batch();
    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }

    // Commit the batch deletion
    await batch.commit();
  }
  // In lib/core/services/firestore_service.dart, add this new function

  Future<void> placeOrder() async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    // 1. Get the user's cart and address
    final cartCollection = _db.collection('users').doc(user.uid).collection('cart');
    final cartSnapshots = await cartCollection.get();
    final userDoc = await _db.collection('users').doc(user.uid).get();
    final address = (userDoc.data() as Map<String, dynamic>)['address'];

    if (cartSnapshots.docs.isEmpty) {
      throw Exception("Cart is empty");
    }

    // 2. Prepare order data
    final items = cartSnapshots.docs.map((doc) => doc.data()).toList();
    final totalPrice = items.fold(0.0, (sum, item) => sum + (item['price'] * item['quantity']));

    // 3. Create a new order document
    await _db.collection('orders').add({
      'userId': user.uid,
      'items': items,
      'totalPrice': totalPrice,
      'address': address,
      'orderDate': Timestamp.now(),
      'status': 'Pending', // You can add order status tracking later
    });

    // 4. Clear the user's cart
    await clearCart();
  }
  // In lib/core/services/firestore_service.dart, add this new function

// GET a stream of the current user's orders
  Stream<QuerySnapshot> getOrdersStream() {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }
    return _db
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('orderDate', descending: true) // Show newest orders first
        .snapshots();
  }
}