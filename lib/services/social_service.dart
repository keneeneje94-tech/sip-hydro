class SocialCircleMember {
  final String id;
  final String name;
  final double progressPercent;

  SocialCircleMember({required this.id, required this.name, required this.progressPercent});
}

abstract class SocialService {
  Future<List<SocialCircleMember>> getCircleMembers(String userId);
}

class MockSocialService implements SocialService {
  @override
  Future<List<SocialCircleMember>> getCircleMembers(String userId) async {
    return [
      SocialCircleMember(id: 'friend1', name: 'Alex', progressPercent: 0.75),
    ];
  }
}
