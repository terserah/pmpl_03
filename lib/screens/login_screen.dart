import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Catatan: Menambahkan state '_isRegisterMode' untuk mengontrol mode tampilan 
  // (toggle antara form Login dan Register dalam satu screen). State '_isLoading' lokal 
  // dihapus karena indikator loading kini dikelola langsung oleh AuthProvider.
  bool _isRegisterMode = false;

  // Catatan: Menambahkan lifecycle 'dispose()' untuk membersihkan (free memory) 
  // TextEditingController saat widget dihancurkan guna mencegah memory leak.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Catatan: Mengubah '_handleLogin' menjadi '_handleSubmit' agar bisa menangani 2 aksi 
  // sekaligus (login atau register) secara dinamis tergantung nilai '_isRegisterMode'.
  Future<void> _handleSubmit() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // Catatan: Pemanggilan fungsi AuthProvider yang kondisional (register / login).
    final success = _isRegisterMode
        ? await auth.register(_emailController.text, _passwordController.text)
        : await auth.login(_emailController.text, _passwordController.text);
        
    if (!mounted) return;

    // Catatan: Menampilkan pesan error dinamis langsung dari Firebase/AuthProvider 
    // (auth.errorMessage), menggantikan pesan error hardcoded sebelumnya.
    if (!success && auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!)),
      );
    }
    // Catatan: Jika sukses, navigasi perpindahan layar ke HomeScreen terjadi otomatis 
    // melalui listener 'authStateChanges()' di main.dart, tanpa perlu Navigator.push manual.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Catatan: Judul AppBar disesuaikan secara dinamis mengikuti mode (Login/Register).
      appBar: AppBar(
          title: Text(_isRegisterMode ? 'Register Notes' : 'Login Notes')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Catatan: Mengubah ikon menjadi 'Icons.note_alt_outlined' menyesuaikan konteks aplikasi catatan.
              const CircleAvatar(
                radius: 36,
                child: Icon(Icons.note_alt_outlined, size: 40),
              ),
              const SizedBox(height: 16),
              // Catatan: Judul header disesuaikan secara dinamis (Buat Akun Baru / Selamat Datang).
              Text(
                _isRegisterMode ? 'Buat Akun Baru' : 'Selamat Datang',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              // Catatan: Subtitle disesuaikan secara dinamis tergantung mode aktif.
              Text(
                _isRegisterMode
                    ? 'Daftar untuk mulai mencatat'
                    : 'Masuk untuk melihat catatan',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                // Catatan: Membungkus tombol dengan Consumer<AuthProvider> untuk memantau 
                // state 'auth.isLoading' secara realtime, sehingga indikator loading dan 
                // status tombol (disabled/enabled) terhubung langsung dengan proses backend di AuthProvider.
                child: Consumer<AuthProvider>(
                  builder: (context, auth, _) => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: auth.isLoading ? null : _handleSubmit,
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isRegisterMode ? 'Register' : 'Login'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Catatan: Mengganti Text petunjuk demo dengan 'TextButton' interaktif 
              // untuk beralih mode antara form 'Login' dan 'Register'.
              TextButton(
                onPressed: () =>
                    setState(() => _isRegisterMode = !_isRegisterMode),
                child: Text(_isRegisterMode
                    ? 'Sudah punya akun? Login'
                    : 'Belum punya akun? Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}