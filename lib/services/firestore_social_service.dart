import 'package:cloud_firestore/cloud_firestore.dart';
import 'social_service.dart';

class FirestoreSocialService implements SocialService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Future<List<SocialCircleMember>> getCircleMembers(String userId) async {
    try {
      // In a real app, we'd have a 'circles' collection or 'friends' subcollection.
      // For this implementation, we'll fetch users that the current user "follows".
      final snapshot = await _db.collection('users').doc(userId).collection('following').get();
      
      List<SocialCircleMember> members = [];
      for (var doc in snapshot.docs) {
        final userData = await _db.collection('users').doc(doc.id).get();
        if (userData.exists) {
          final data = userData.data()!;
          members.add(SocialCircleMember(
            id: doc.id,
            name: data['displayName'] ?? 'User',
            progressPercent: (data['todayConsumed'] ?? 0) / (data['dailyTarget'] ?? 2500),
          ));
        }
      }
      return members;
    } catch (e) {
      print('FirestoreSocialService Error: $e');
      return [];
    }
  }
}
