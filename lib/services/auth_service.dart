import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> login(
    String email,
    String password,
    String expectedRole,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();

        if (!doc.exists || doc.data() == null) {
          await _auth.signOut();
          throw Exception('User profile not found in database.');
        }

        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String actualRole = data['role'] ?? 'user';
        String status = data['status'] ?? 'pending';

        // 1. Check Role Match
        bool roleMatches = false;
        if (expectedRole == 'OKU User' && actualRole == 'user') {
          roleMatches = true;
        } else if (expectedRole == 'Security Personnel' &&
            actualRole == 'security') {
          roleMatches = true;
        } else if (expectedRole == 'Administrator' && actualRole == 'admin') {
          roleMatches = true;
        }

        if (!roleMatches) {
          await _auth.signOut();
          throw Exception(
            'Access denied: Your account is not registered as $expectedRole.',
          );
        }

        // 2. Check Approval Status (Only for OKU Users)
        if (actualRole == 'user') {
          if (status == 'rejected') {
            await _auth.signOut();
            throw Exception(
              'Your OKU registration was rejected. Please contact the Admin.',
            );
          }
          if (status != 'approved') {
            await _auth.signOut();
            throw Exception(
              'Your account is still pending approval by the Admin.',
            );
          }
        }

        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        throw Exception('Invalid email or password.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Please enter a valid email address.');
      } else if (e.code == 'too-many-requests') {
        throw Exception('Too many failed attempts. Please try again later.');
      }
      throw Exception(e.message ?? 'Authentication failed.');
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> register(
    String email,
    String password,
    Map<String, dynamic> userData,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _firestore.collection('users').doc(result.user!.uid).set({
        ...userData,
        'uid': result.user!.uid,
        'email': email,
        'status': 'pending',
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Sign out immediately so pending users aren't kept signed in before approval
      await _auth.signOut();
      return result.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception('This email is already registered.');
      } else if (e.code == 'weak-password') {
        throw Exception('Password must be at least 6 characters.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Please enter a valid email address.');
      }
      throw Exception(e.message ?? 'Registration failed.');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
