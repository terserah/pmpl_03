// Catatan: Import 'firebase_auth' menggunakan 'hide AuthProvider' untuk menghindari 
// bentrokan nama (naming collision) dengan class AuthProvider kustom milik aplikasi.
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// Catatan: Signature main() diubah menjadi 'Future<void>' dan 'async' karena 
// proses penyiapan/inisialisasi Firebase bersifat asynchronous (membutuhkan await).
Future<void> main() async {
  // Catatan: Wajib dipanggil untuk memastikan Flutter Engine sudah siap sebelum 
  // menjalankan platform channel / fungsi async sebelum runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Catatan: Inisialisasi Firebase Core sesuai konfigurasi platform aktif dari firebase_options.dart.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Catatan: Mematikan verifikasi keamanan otomatis (seperti reCAPTCHA/Play Integrity) 
  // khusus saat mode debug untuk mempermudah testing autentikasi.
  if (kDebugMode) {
    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
  }

  // Catatan: Instance 'authProvider' dibuat manual di luar Widget Tree agar dapat 
  // dihubungkan langsung ke listener Firebase Auth secara realtime.
  final authProvider = AuthProvider();

  // Catatan: Mendengarkan alur perubahan status autentikasi dari Firebase (login/logout/sesi) 
  // dan menyinkronkannya ke authProvider.
  FirebaseAuth.instance.authStateChanges().listen(authProvider.setUser);

  runApp(
    MultiProvider(
      providers: [
        // Catatan: Menggunakan '.value' karena objek 'authProvider' sudah diinisialisasi sebelumnya 
        // di luar MultiProvider, sehingga Provider mendistribusikan instance yang sudah ada.
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => DataProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Catatan: Judul aplikasi diperbarui untuk mencerminkan integrasi Provider + Firebase Auth.
      title: 'Provider + Firebase Auth App',
      theme: AppTheme.light,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isAuthenticated
              ? const HomeScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}