
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:provider/provider.dart';
import '../layanan/layanan_notifikasi.dart';
import 'halaman_menu.dart';
import '../provider/provider_menu.dart';
import '../service/layanan_api.dart';
import '../lokal/sumber_lokal_pesanan.dart';
import '../sinkronisasi/pengirim_antrean.dart';

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});
  

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}


class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeksTab = 0;

  late final PengirimAntrean _pengirim;
  StreamSubscription<List<ConnectivityResult>>? _langganan;

  static const List<Widget> _isiTab = [
    HalamanMenu(),
    Center(child: Text('Keranjang masih kosong')),
    Center(child: Text('Halaman akun')),
  ];

  @override
void initState() {
  super.initState();
  unawaited(siapkanNotifikasi());
  dengarkanNotifikasi();

  _pengirim = PengirimAntrean(
    layanan: LayananApi(),
    lokal: SumberLokalPesanan(),
  );

    // Periksa antrean ketika halaman utama dibuka.
    unawaited(_sinkronkanAntrean());

    // Pantau perubahan koneksi internet.
    _langganan = Connectivity()
        .onConnectivityChanged
        .listen(_tanganiPerubahanKoneksi);
  }

  // Menjalankan sinkronisasi antrean.
  Future<void> _sinkronkanAntrean() async {
    try {
      final hasil = await _pengirim.jalankan();

      debugPrint(
        'Sinkronisasi selesai: '
        'terkirim=${hasil.terkirim}, '
        'gagal=${hasil.gagal}, '
        'ditunda=${hasil.ditunda}',
      );
    } catch (e) {
      debugPrint('Sinkronisasi antrean gagal: $e');
    }
  }

  // Dipanggil ketika koneksi berubah.
  void _tanganiPerubahanKoneksi(
    List<ConnectivityResult> hasil,
  ) {
    final adaJaringan = hasil.any(
      (koneksi) => koneksi != ConnectivityResult.none,
    );

    if (!adaJaringan || !mounted) return;

    debugPrint('Koneksi internet terdeteksi.');

    // Kirim pesanan yang masih menunggu.
    unawaited(_sinkronkanAntrean());

    // Muat ulang menu dari server.
    unawaited(_muatMenu());
  }

  Future<void> _muatMenu() async {
    try {
      await context.read<ProviderMenu>().muat();
    } catch (e) {
      debugPrint('Gagal memuat ulang menu: $e');
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isiTab[_indeksTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() {
            _indeksTab = indeks;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text('Kantin Informatika'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/tentang');
              },
            ),
          ],
        ),
      ),
    );
  }
}
