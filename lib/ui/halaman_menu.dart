
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/menu.dart';
import 'kartu_menu.dart';
import 'halaman_rinci_menu.dart';
import '../uji_jaringan.dart';
import '../provider/provider_menu.dart';

class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key});

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  int _jumlahBuild = 0;
  String _kategoriTerpilih = 'semua';
  bool _tampilanGrid = false;
  late final TextEditingController _kataKunci;

  @override
  void initState() {
    super.initState();
    _kataKunci = TextEditingController();

    ujiJaringan();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _muat();
      }
    });
  }

  @override
  void dispose() {
    _kataKunci.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    await context.read<ProviderMenu>().muat();
  }

  List<Menu> menuTersaring(List<Menu> daftar) {
    final kunci = _kataKunci.text.toLowerCase().trim();

    var hasil = daftar.where((menu) {
      return menu.nama.toLowerCase().contains(kunci) ||
          menu.kategori.toLowerCase().contains(kunci);
    }).toList();

    if (_kategoriTerpilih != 'semua') {
      hasil = hasil.where((menu) {
        return menu.kategori.toLowerCase() == _kategoriTerpilih;
      }).toList();
    }

    return hasil;
  }

  void _bukaRinciMenu(Menu menu) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HalamanRinciMenu(menu: menu),
      ),
    );
  }

  String _format(DateTime? waktu) {
    if (waktu == null) return '-';

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return 'pukul $jam.$menit';
  }

  Widget _isiMenu(
    ProviderMenu provider,
    List<Menu> hasil,
  ) {
    if (provider.keadaan == KeadaanMuat.awal ||
        provider.keadaan == KeadaanMuat.memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.keadaan == KeadaanMuat.gagal) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 8),
            Text(provider.pesanGalat ?? 'Gagal memuat menu'),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _muat,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.daftar.isEmpty) {
      return const Center(
        child: Text('Belum ada menu hari ini'),
      );
    }

    if (hasil.isEmpty) {
      return const Center(
        child: Text('Menu tidak ditemukan'),
      );
    }

    if (_tampilanGrid) {
      return LayoutBuilder(
        builder: (context, batasan) {
          final jumlahKolom = batasan.maxWidth < 600 ? 1 : 2;
          final rasio = jumlahKolom == 1 ? 2.5 : 1.0;

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: jumlahKolom,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: rasio,
            ),
            itemCount: hasil.length,
            itemBuilder: (context, indeks) {
              final menu = hasil[indeks];

              return InkWell(
                onTap: () => _bukaRinciMenu(menu),
                child: KartuMenuPetak(menu: menu),
              );
            },
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: hasil.length,
      itemBuilder: (context, indeks) {
        final menu = hasil[indeks];

        return InkWell(
          onTap: () => _bukaRinciMenu(menu),
          child: KartuMenu(
            menu: menu,
            onTap: () => _bukaRinciMenu(menu),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _jumlahBuild++;
debugPrint('HalamanMenu build ke-$_jumlahBuild');
    final provider = context.watch<ProviderMenu>();

    final daftar = provider.daftar;
    final hasil = menuTersaring(daftar);

    final menuTersedia =
        daftar.where((menu) => menu.tersedia).toList();

    final jumlahMenuTersedia = menuTersedia.length;

    final totalHarga = menuTersedia.fold<int>(
      0,
      (total, menu) => total + menu.harga,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Kantin'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: _tampilanGrid
                ? 'Tampilkan daftar'
                : 'Tampilkan petak',
            icon: Icon(
              _tampilanGrid
                  ? Icons.view_list
                  : Icons.grid_view,
            ),
            onPressed: () {
              setState(() {
                _tampilanGrid = !_tampilanGrid;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (provider.dariCache)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Text(
                'Menampilkan data tersimpan per '
                '${_format(provider.diperbaruiPada)}',
                style: const TextStyle(fontSize: 13),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _kataKunci,
              decoration: InputDecoration(
                hintText: 'Cari menu',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _kataKunci.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (teks) {
                setState(() {});
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Wrap(
              spacing: 8,
              children: [
                _chipKategori('semua'),
                _chipKategori('makanan'),
                _chipKategori('minuman'),
              ],
            ),
          ),

          Expanded(
            child: _isiMenu(provider, hasil),
          ),

          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.teal.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Menu tersedia: $jumlahMenuTersedia'),
                  Text('Total harga: Rp$totalHarga'),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
  onPressed: () {
    Navigator.pushNamed(context, '/lokasi');
  },
  icon: const Icon(Icons.location_on),
  label: const Text('Cek Lokasi'),
),
    );
  }

  Widget _chipKategori(String kategori) {
    return ChoiceChip(
      label: Text(
        kategori[0].toUpperCase() + kategori.substring(1),
      ),
      selected: _kategoriTerpilih == kategori,
      onSelected: (dipilih) {
        setState(() {
          _kategoriTerpilih = kategori;
        });
      },
    );
  }
}
