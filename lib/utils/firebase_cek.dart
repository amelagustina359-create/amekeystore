import '../firebase_options.dart';

/// False bila `firebase_options.dart` masih berisi placeholder 'ISI_...'.
bool firebaseSudahDiatur() {
  return !DefaultFirebaseOptions.currentPlatform.projectId.startsWith('ISI');
}
