import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;
  String? get userId => _auth.currentUser?.uid;

  // Authentication
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(), // Normalize email
        password: password,
      );

      // Get user ID safely - handle type casting errors
      String? userId;
      try {
        userId = userCredential.user?.uid;
      } catch (e) {
        // If type casting error occurs, try to get user ID from currentUser
        if (_auth.currentUser != null) {
          userId = _auth.currentUser!.uid;
          print('⚠️ Type casting error accessing userCredential.user, using currentUser instead');
        } else {
          // If we can't get user ID, this is a real error
          throw Exception('Could not get user ID after sign up');
        }
      }

      // If we still don't have a user ID, this is a critical error
      if (userId == null) {
        throw Exception('User account created but user ID is not available');
      }

      // Create user document in Firestore
      await _firestore.collection('users').doc(userId).set({
        'email': email.trim().toLowerCase(),
        'userName': fullName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update display name (optional - wrapped in try-catch to avoid breaking signup)
      try {
        final user = _auth.currentUser;
        if (user != null) {
          await user.updateProfile(displayName: fullName);
          await user.reload();
        }
      } catch (e) {
        // Ignore display name update errors - not critical since we store it in Firestore
        print('⚠️ Could not update display name: $e');
      }

      // Return userCredential if available, otherwise create a mock one
      // The important thing is that the user is created in Firebase Auth and Firestore
      return userCredential;
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'This email is already registered. Please try logging in instead.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak. Please use a stronger password.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled. Please contact support.';
          break;
        default:
          errorMessage = 'Sign up failed: ${e.message ?? e.code}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      // Check if it's the type casting error - if user is authenticated, allow it
      final errorStr = e.toString();
      if ((errorStr.contains('PigeonUserDetails') || 
           errorStr.contains('List<Object?>') ||
           errorStr.contains('type cast')) && 
          _auth.currentUser != null) {
        // User is actually authenticated despite the error
        print('✅ User authenticated (ignoring type casting error): $e');
        // Check if user document was created
        final userId = _auth.currentUser!.uid;
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (!userDoc.exists) {
          // Create user document if it doesn't exist
          await _firestore.collection('users').doc(userId).set({
            'email': email.trim().toLowerCase(),
            'userName': fullName,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        // Re-throw with a specific message that signup screen can catch
        throw Exception('TYPE_CAST_ERROR_BUT_AUTHENTICATED');
      }
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(), // Normalize email
        password: password,
      );

      // Reload user to ensure all data is properly loaded (wrapped in try-catch to avoid type casting errors)
      try {
        await userCredential.user?.reload();
      } catch (e) {
        // Ignore reload errors - user is still authenticated
        print('⚠️ Could not reload user after sign in: $e');
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email. Please sign up.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          errorMessage = 'Incorrect email or password. Please check your credentials and try again.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled. Please contact support.';
          break;
        default:
          errorMessage = 'Sign in failed: ${e.message ?? e.code}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      // Check if it's the type casting error - if user is authenticated, allow it
      final errorStr = e.toString();
      if ((errorStr.contains('PigeonUserDetails') || 
           errorStr.contains('List<Object?>') ||
           errorStr.contains('type cast')) && 
          _auth.currentUser != null) {
        // User is actually authenticated despite the error
        print('✅ User authenticated (ignoring type casting error): $e');
        // Re-throw with a specific message that login screen can catch
        throw Exception('TYPE_CAST_ERROR_BUT_AUTHENTICATED');
      }
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Password reset
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim().toLowerCase(),
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        default:
          errorMessage = 'Failed to send password reset email: ${e.message ?? e.code}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to send password reset email: ${e.toString()}');
    }
  }

  // User Profile
  Future<Map<String, dynamic>> getUserProfile() async {
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore.collection('users').doc(userId!).get();
    if (!doc.exists) {
      throw Exception('User profile not found');
    }
    return doc.data()!;
  }

  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId!).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Upload profile picture
  Future<String> uploadProfilePicture(File imageFile) async {
    if (userId == null) throw Exception('User not authenticated');

    try {
      final ref = _storage.ref().child('profile_pictures/$userId.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile picture: ${e.toString()}');
    }
  }

  // Nutrition Data
  Future<void> syncNutritionData({
    required String date,
    required List<Map<String, dynamic>> foods,
    required int waterMl,
  }) async {
    if (userId == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(userId!)
        .collection('nutrition')
        .doc(date)
        .set({
      'foods': foods,
      'waterMl': waterMl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getNutritionData(String date) async {
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore
        .collection('users')
        .doc(userId!)
        .collection('nutrition')
        .doc(date)
        .get();

    return doc.data();
  }

  Stream<QuerySnapshot> getNutritionHistory() {
    if (userId == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(userId!)
        .collection('nutrition')
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // Get all nutrition data (all dates)
  Future<Map<String, Map<String, dynamic>>> getAllNutritionData() async {
    if (userId == null) throw Exception('User not authenticated');

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId!)
          .collection('nutrition')
          .get();

      final Map<String, Map<String, dynamic>> nutritionData = {};
      for (var doc in snapshot.docs) {
        nutritionData[doc.id] = doc.data();
      }
      return nutritionData;
    } catch (e) {
      print('❌ Error getting all nutrition data: $e');
      return {};
    }
  }

  // Fitness Data
  Future<void> syncFitnessData(Map<String, dynamic> fitnessData) async {
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId!).set({
      'fitness': fitnessData,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getFitnessData() async {
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore.collection('users').doc(userId!).get();
    return doc.data()?['fitness'] as Map<String, dynamic>?;
  }

  // Sleep Data
  Future<void> syncSleepData(Map<String, dynamic> sleepData) async {
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId!).set({
      'sleep': sleepData,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getSleepData() async {
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore.collection('users').doc(userId!).get();
    return doc.data()?['sleep'] as Map<String, dynamic>?;
  }

  // Sync All Data
  Future<void> syncAllData(Map<String, dynamic> allData) async {
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId!).set({
      ...allData,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Get All Data
  Future<Map<String, dynamic>> getAllData() async {
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore.collection('users').doc(userId!).get();
    if (!doc.exists) {
      return {};
    }
    return doc.data()!;
  }

  // Listen to user data changes
  Stream<DocumentSnapshot> getUserDataStream() {
    if (userId == null) throw Exception('User not authenticated');

    return _firestore.collection('users').doc(userId!).snapshots();
  }

  // Auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}

