import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../dominio/repositorios/i_auth_repository.dart';

class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Stream<User?> get user => _firebaseAuth.authStateChanges();

  @override
  Future<User?> loginComEmailSenha(String email, String senha) async {
    try {
      final result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      return result.user;
    } catch (e) {
      // Aqui você pode tratar erros específicos do Firebase (user-not-found, wrong-password, etc)
      rethrow;
    }
  }

  @override
  Future<User?> cadastrarComEmailSenha(String email, String senha, String nome) async {
    try {
      final result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );
      
      // Atualiza o nome de exibição imediatamente
      if (result.user != null) {
        await result.user!.updateDisplayName(nome);
        await result.user!.reload(); // Garante que o user local tenha o nome atualizado
      }
      
      return _firebaseAuth.currentUser;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<User?> loginComGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Usuário cancelou

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      
      return userCredential.user;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}
