import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final UserService _userService = UserService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Connexion avec email
  Future<UserCredential> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Crée ou met à jour le profil utilisateur dans Firestore
    await _userService.createOrUpdateUser();
    return credential;
  }

  /// Inscription avec email
  Future<void> registerWithEmail(String email, String password,
      {String? name}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Si tu veux enregistrer le nom dans le profil utilisateur :
    if (name != null && name.isNotEmpty) {
      await credential.user?.updateDisplayName(name);
    }
  }

  /// Connexion via Google
  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Connexion annulée');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential);

    // Crée ou met à jour l’utilisateur Google
    await _userService.createOrUpdateUser();
    return result;
  }

  /// Utilisateur actuellement connecté
  static User? get currentUser => FirebaseAuth.instance.currentUser;

  /// Déconnexion
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}
