import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutterapp/firebase_options.dart';
import 'package:flutterapp/service/authservice.dart';
import 'package:flutterapp/service/dto/post.dart';

class FirebaseEmulatorSetup {
  static const emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );

  static const int authPort = 9099;
  static const int firestorePort = 8080;

  static bool _initialized = false;

  /// Initializes Firebase and connects the Auth and Firestore emulators.
  /// Idempotent: calling it multiple times in the same VM is safe.
  static Future<void> initialize() async {
    if (_initialized) return;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    await FirebaseAuth.instance.useAuthEmulator(
      emulatorHost,
      authPort,
      automaticHostMapping: false,
    );

    FirebaseFirestore.instance.useFirestoreEmulator(
      emulatorHost,
      firestorePort,
      automaticHostMapping: false,
    );

    _initialized = true;
  }

  /// Creates the guest account in the Auth emulator if it does not exist yet.
  static Future<void> ensureGuestUser() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: AuthService.guestUserEmail,
        password: AuthService.guestUserPassword,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;
    }
    await FirebaseAuth.instance.signOut();
  }

  /// Idempotently seeds an initial test post (e.g. for auth_flow_test).
  static Future<void> seedInitialPost() async {
    await FirebaseFirestore.instance
        .collection('posts')
        .doc('seed-post-1')
        .set(
          Post(
            numberOfComments: 0,
            likes: const [],
            name: 'Test User',
            text: 'Seeded integration test post',
            timeStamp: DateTime.now(),
            userFromUserTableId: 'seed-user-1',
            userId: 'seed-user-1',
            useremail: 'seed@example.com',
            username: 'testuser',
          ).toFirestore(),
        );
  }

  /// Deletes all documents of a top-level collection in the Firestore emulator.
  static Future<void> clearCollection(String collectionPath) async {
    final snapshot = await FirebaseFirestore.instance
        .collection(collectionPath)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
