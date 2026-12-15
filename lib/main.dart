
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'ui/halaman_utama.dart';
import 'ui/halaman_tentang.dart';
import 'provider/provider_menu.dart';
import 'halaman/halaman_foto_menu.dart';
import 'halaman/halaman_lokasi.dart';
import 'layanan/layanan_notifikasi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ProviderMenu(),
      child: const AplikasiKantin(),
    ),
  );
}

class AplikasiKantin extends StatelessWidget {
  const AplikasiKantin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: kunciNavigasi,
      scaffoldMessengerKey: kunciSnackbar,
      debugShowCheckedModeBanner: false,
      title: 'Kantin Informatika',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/foto-menu',
      routes: {
        '/': (context) => const HalamanUtama(),
        '/tentang': (context) => const HalamanTentang(),
        '/foto-menu': (context) => const HalamanFotoMenu(),
        '/lokasi': (context) => const HalamanLokasi(),
        '/pesanan': (context) {
          final id = ModalRoute.of(context)!.settings.arguments;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Detail Pesanan'),
            ),
            body: Center(
              child: Text('Pesanan #$id'),
            ),
          );
        },
      },
    );
  }
}
