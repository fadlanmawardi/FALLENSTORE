import 'package:firebase_core/firebase_core.dart';

/// Konfigurasi Firebase untuk Web.
///
/// 🔴 WAJIB: Ganti semua nilai di bawah dengan konfigurasi dari Firebase Console-mu.
///
/// Cara dapatkan nilai ini:
/// 1. Buka https://console.firebase.google.com
/// 2. Pilih project kamu
/// 3. Project Settings ⚙️ > General > Your apps
/// 4. Pilih atau tambah Web App (</>)
/// 5. Copy objek `firebaseConfig` dari SDK snippet
/// 6. Paste nilainya ke bawah ini
///
/// Contoh isi yang benar:
///   apiKey: "AIzaSyAbCdEfGhIjKlMnOpQrStUvWxYz123456789",
///   authDomain: "fallenstore-abc123.firebaseapp.com",
///   projectId: "fallenstore-abc123",
///   ...
const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBxb2LxFyRTCaRVyGUvTzCkwh_MvXyMNgM',
  authDomain: 'fallenstore-256e7.firebaseapp.com',
  projectId: 'fallenstore-256e7',
  storageBucket: 'fallenstore-256e7.firebasestorage.app',
  messagingSenderId: '955196821658',
  appId: '1:955196821658:web:973d3edc934c584c93cf23',
);
