import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create or update user profile
  Future<void> createOrUpdateUserProfile(User user) async {
    final userRef = _firestore.collection('users').doc(user.uid);
    final leaderboardRef = _firestore.collection('leaderboard').doc(user.uid);

    final userDoc = await userRef.get();
    final userData = {
      'email': user.email,
      'name': user.displayName ?? 'Anonymous',
      'photoURL': user.photoURL,
      'provider': user.providerData.isNotEmpty ? user.providerData[0].providerId : 'email',
      'lastUpdated': FieldValue.serverTimestamp(),
      if (!userDoc.exists) 'role': 'user', // Set default role if new user
    };

    // Update user document
    await userRef.set(userData, SetOptions(merge: true));

    // Update leaderboard document
    await leaderboardRef.set({
      ...userData,
      'points': FieldValue.increment(0), // Initialize points if not exists
    }, SetOptions(merge: true));
  }

  // Get current user's points
  Future<int> getUserPoints() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['points'] ?? 0;
  }

  // Add points to user
  Future<void> addPoints(int points) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    final leaderboardRef = _firestore.collection('leaderboard').doc(user.uid);

    // Count total scans for this user
    final scanCount = (await _firestore.collection('scans').where('userId', isEqualTo: user.uid).get()).docs.length;

    // Update user document
    await userRef.set({
      'points': FieldValue.increment(points),
      'itemsScanned': scanCount,
      'email': user.email,
      'name': user.displayName ?? 'Anonymous',
      'photoURL': user.photoURL,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Update leaderboard document
    await leaderboardRef.set({
      'points': FieldValue.increment(points),
      'itemsScanned': scanCount,
      'email': user.email,
      'name': user.displayName ?? 'Anonymous',
      'photoURL': user.photoURL,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Add points transaction to points_history subcollection
    await userRef.collection('points_history').add({
      'type': 'earned',
      'points': points,
      'timestamp': FieldValue.serverTimestamp(),
      'description': 'Points earned from scan',
    });

    // Update ranks for all users
    await updateAllUserRanks();
  }

  // Recalculate itemsScanned for all users (for data consistency)
  Future<void> recalculateAllItemsScanned() async {
    final usersSnapshot = await _firestore.collection('users').get();
    for (final userDoc in usersSnapshot.docs) {
      final userId = userDoc.id;
      final scanCount = (await _firestore.collection('scans').where('userId', isEqualTo: userId).get()).docs.length;
      await _firestore.collection('users').doc(userId).set({'itemsScanned': scanCount}, SetOptions(merge: true));
      await _firestore.collection('leaderboard').doc(userId).set({'itemsScanned': scanCount}, SetOptions(merge: true));
    }
  }

  // Update ranks for all users based on points
  Future<void> updateAllUserRanks() async {
    final leaderboardSnapshot = await _firestore
        .collection('leaderboard')
        .orderBy('points', descending: true)
        .get();
    int rank = 1;
    for (final doc in leaderboardSnapshot.docs) {
      await doc.reference.set({'rank': rank}, SetOptions(merge: true));
      final userId = doc.id;
      await _firestore.collection('users').doc(userId).set({'rank': rank}, SetOptions(merge: true));
      rank++;
    }
  }

  // Get leaderboard stream
  Stream<QuerySnapshot> getLeaderboardStream() {
    return _firestore
        .collection('leaderboard')
        .orderBy('points', descending: true)
        .limit(10)
        .snapshots();
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data();
  }

  // Picker-specific methods
  Future<void> updatePickerProfile({
    required String userId,
    required List<String> assignedZones,
    required int targetCollections,
    String? phone,
    String? vehicleNumber,
  }) async {
    final userRef = _firestore.collection('users').doc(userId);
    
    await userRef.update({
      'assignedZones': assignedZones,
      'targetCollections': targetCollections,
      'phone': phone,
      'vehicleNumber': vehicleNumber,
      'todayCollections': 0,
      'totalCollections': FieldValue.increment(0),
      'rating': 0.0,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCollectionStatus({
    required String userId,
    required String collectionId,
    required String status,
    String? notes,
  }) async {
    final collectionRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('collections')
        .doc(collectionId);

    await collectionRef.update({
      'status': status,
      'notes': notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (status == 'completed') {
      final userRef = _firestore.collection('users').doc(userId);
      await userRef.update({
        'todayCollections': FieldValue.increment(1),
        'totalCollections': FieldValue.increment(1),
      });
    }
  }

  Stream<QuerySnapshot> getPickerCollections(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('collections')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getPickerSchedule(String userId) {
    return _firestore
        .collection('schedules')
        .where('pickerId', isEqualTo: userId)
        .orderBy('date')
        .snapshots();
  }

  Future<void> reportZoneIssue({
    required String zoneId,
    required String userId,
    required String issueType,
    required String description,
  }) async {
    await _firestore.collection('zone_issues').add({
      'zoneId': zoneId,
      'reportedBy': userId,
      'issueType': issueType,
      'description': description,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
} 