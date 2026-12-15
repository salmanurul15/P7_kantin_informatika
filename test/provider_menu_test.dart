
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/model/menu.dart';
import 'package:kantin_informatika/service/galat_api.dart';
import 'package:kantin_informatika/service/layanan_api.dart';
import 'package:kantin_informatika/lokal/sumber_lokal.dart';
import 'package:kantin_informatika/provider/provider_menu.dart';

Menu buatMenu(int id, String nama) {
  return Menu(
    id: id,
    nama: nama,
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );
}

class LayananApiPalsu extends LayananApi {
  LayananApiPalsu({
    this.serverGagal = false,
  });

  final bool serverGagal;

  @override
  Future<List<Menu>> ambilMenu() async {
    if (serverGagal) {
      throw GagalJaringan('tes: server mati');
    }

    return [buatMenu(1, 'Nasi Goreng')];
  }
}

class SumberLokalMenuPalsu extends SumberLokalMenu {
  SumberLokalMenuPalsu(this.data);

  final List<Menu> data;

  @override
  Future<List<Menu>> bacaMenu() async {
    return data;
  }

  @override
  Future<DateTime?> waktuPembaruan() async {
    return DateTime(2026, 12, 9, 10, 35);
  }

  @override
  Future<void> simpanMenu(List<Menu> daftar) async {}
}

void main() {
  test('server berhasil: menu terbaru yang tampil', () async {
    final prov = ProviderMenu(
      layanan: LayananApiPalsu(),
      lokal: SumberLokalMenuPalsu([]),
    );

    await prov.muat();

    expect(prov.daftar.single.nama, 'Nasi Goreng');
    expect(prov.dariCache, isFalse);
    expect(prov.keadaan, KeadaanMuat.berhasil);
  });

  test('server gagal: menu cache tetap tampil', () async {
    final prov = ProviderMenu(
      layanan: LayananApiPalsu(serverGagal: true),
      lokal: SumberLokalMenuPalsu([
        buatMenu(2, 'Soto Ayam'),
      ]),
    );

    await prov.muat();

    expect(prov.daftar.single.nama, 'Soto Ayam');
    expect(prov.dariCache, isTrue);
    expect(prov.keadaan, KeadaanMuat.berhasil);
  });
}
