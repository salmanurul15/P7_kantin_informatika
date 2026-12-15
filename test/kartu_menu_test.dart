import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/model/menu.dart';
import 'package:kantin_informatika/ui/kartu_menu.dart';

void main() {
  const menuContoh = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );

  testWidgets('KartuMenu menampilkan nama dan harga', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: KartuMenu(menu: menuContoh)),
      ),
    );

    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Rp15000'), findsOneWidget);
  });
}
