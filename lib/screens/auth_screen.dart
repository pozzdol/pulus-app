import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  String _status = "Memindai keamanan...";

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      // Cek apakah HP punya hardware biometrik/pin
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      bool isDeviceSupported = await auth.isDeviceSupported();

      if (!canCheckBiometrics && !isDeviceSupported) {
        setState(() => _status = "Perangkat tidak mendukung keamanan.");
        // Jika tidak ada keamanan, langsung masuk aja (atau blokir, terserah logic Anda)
        _goToHome();
        return;
      }

      // PROSES AUTENTIKASI UTAMA
      // Menggunakan basic params untuk kompatibilitas maksimal
      authenticated = await auth.authenticate(
        localizedReason: 'Scan sidik jari atau wajah untuk masuk',
        // options/stickyAuth dihilangkan sementara karena isu versi environment user
      );
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
      return;
    }

    if (!mounted) return;

    if (authenticated) {
      _goToHome();
    } else {
      setState(() => _status = "Gagal masuk. Coba lagi.");
    }
  }

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Colors.teal),
            const SizedBox(height: 20),
            Text(_status, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            // Tombol coba lagi jika user membatalkan dialog
            if (_status.contains("Gagal"))
              ElevatedButton(
                onPressed: _authenticate,
                child: const Text("Coba Lagi"),
              ),
          ],
        ),
      ),
    );
  }
}
