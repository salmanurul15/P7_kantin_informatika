
import 'package:flutter/material.dart';

import '../model/menu.dart';
import '../ui/form_pesanan.dart';
import '../model/pesanan.dart';

class HalamanRinciMenu extends StatefulWidget {
  const HalamanRinciMenu({super.key, required this.menu});

  final Menu menu;

  @override
  State<HalamanRinciMenu> createState() => _HalamanRinciMenuState();
}

class _HalamanRinciMenuState extends State<HalamanRinciMenu> {
  int _porsiDipesan = 0;
  Pesanan? _pesananTerakhir;

  Future<void> _bukaForm() async {
    final hasil = await Navigator.of(context).push<Pesanan>(
      MaterialPageRoute<Pesanan>(
        builder: (context) => FormPesanan(menu: widget.menu),
      ),
    );

    if (!mounted || hasil == null) return;

    setState(() {
      _pesananTerakhir = hasil;
      _porsiDipesan += hasil.item.fold<int>(
        0,
        (total, item) => total + item.porsi,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menu.nama)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${widget.menu.kategori}'),
            Text('Harga: Rp${widget.menu.harga}'),
            Text(widget.menu.catatan ?? 'Tanpa catatan'),
            Text(widget.menu.tersedia ? 'Tersedia' : 'Sedang habis'),

            const SizedBox(height: 24),

            Text('Sudah dipesan: $_porsiDipesan porsi'),

            if (_pesananTerakhir != null) ...[
              const SizedBox(height: 12),
              Text('ID Pesanan: ${_pesananTerakhir!.id}'),
              Text('Nama: ${_pesananTerakhir!.namaPembeli}'),
              Text('Total: Rp${_pesananTerakhir!.total}'),
            ],

            const SizedBox(height: 16),

            FilledButton(
              onPressed: widget.menu.tersedia ? _bukaForm : null,
              child: const Text('Pesan'),
            ),
          ],
        ),
      ),
    );
  }
}
