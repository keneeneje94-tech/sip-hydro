abstract class AuthService {
  Stream<String?> get onAuthStateChanged;
  Future<void> signInWithGoogle();
  Future<void> signInWithApple();
  Future<void> signOut();
  String? get currentUserId;
}

class MockAuthService implements AuthService {
  String? _userId;
  
  @override
  Stream<String?> get onAuthStateChanged => Stream.value(_userId);

  @override
  Future<void> signInWithGoogle() async {
    _userId = 'mock_google_id';
  }

  @override
  Future<void> signInWithApple() async {
    _userId = 'mock_apple_id';
  }

  @override
  Future<void> signOut() async {
    _userId = null;
  }

  @override
  String? get currentUserId => _userId;
}
