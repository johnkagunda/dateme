import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nexy/models/user_model.dart';

class MatchingLogic {
  static Future<List<UserModel>> findMatches(
    UserModel currentUser, {
    int limit = 10,
  }) async {
    try {
      // Get users within the preferred age range
      final usersQuery = await FirebaseFirestore.instance
          .collection('users')
          .where(
            'age',
            isGreaterThanOrEqualTo: currentUser.preferredAgeRange.min,
          )
          .where('age', isLessThanOrEqualTo: currentUser.preferredAgeRange.max)
          .where(FieldPath.documentId, isNotEqualTo: currentUser.uid)
          .limit(limit)
          .get();

      final potentialMatches = usersQuery.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .where((user) => _isCompatibleMatch(currentUser, user))
          .toList();

      // Sort by match score (number of shared interests)
      potentialMatches.sort((a, b) {
        final aScore = _calculateMatchScore(currentUser, a);
        final bScore = _calculateMatchScore(currentUser, b);
        return bScore.compareTo(aScore); // Sort descending
      });

      return potentialMatches;
    } catch (e) {
      print('Error in matching: $e');
      return [];
    }
  }

  static bool _isCompatibleMatch(UserModel user1, UserModel user2) {
    // Check if user2's age is within user1's preferred range and vice versa
    final ageCompatible =
        user2.age >= user1.preferredAgeRange.min &&
        user2.age <= user1.preferredAgeRange.max &&
        user1.age >= user2.preferredAgeRange.min &&
        user1.age <= user2.preferredAgeRange.max;

    // Check if they share at least one interest
    final interestsCompatible = user1.interests.any(
      (interest) => user2.interests.contains(interest),
    );

    return ageCompatible && interestsCompatible;
  }

  static int _calculateMatchScore(UserModel user1, UserModel user2) {
    // Count shared interests
    final sharedInterests = user1.interests
        .where((interest) => user2.interests.contains(interest))
        .length;

    // Calculate age difference score (smaller difference = higher score)
    final ageDifference = (user1.age - user2.age).abs();
    final ageScore = (100 - ageDifference).clamp(0, 100);

    // Weighted score (70% interests, 30% age)
    return ((sharedInterests * 70) + (ageScore * 30)).toInt();
  }

  static Future<void> saveMatch(UserModel user1, UserModel user2) async {
    final batch = FirebaseFirestore.instance.batch();

    // Create match document for both users
    final matchId = '${user1.uid}_${user2.uid}';
    final matchDoc = FirebaseFirestore.instance
        .collection('matches')
        .doc(matchId);

    batch.set(matchDoc, {
      'users': [user1.uid, user2.uid],
      'matchedAt': FieldValue.serverTimestamp(),
      'matchScore': _calculateMatchScore(user1, user2),
    });

    // Update both users' matchedWith lists
    final user1Ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user1.uid);
    final user2Ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user2.uid);

    batch.update(user1Ref, {
      'matchedWith': FieldValue.arrayUnion([user2.uid]),
    });

    batch.update(user2Ref, {
      'matchedWith': FieldValue.arrayUnion([user1.uid]),
    });

    await batch.commit();
  }
}
