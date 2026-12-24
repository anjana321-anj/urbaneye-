import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Shared Firestore instance targeting the existing database in Firebase project
/// `gen-lang-client-0413588980` (which has no `(default)` database).
const String kFirestoreDatabaseId =
    'ai-studio-9afdba17-fabe-4eae-ab60-6b66c333d472';

FirebaseFirestore get appFirestore => FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: kFirestoreDatabaseId,
    );
