// ignore_for_file: prefer_initializing_formals
import '../lokal/sumber_lokal_pesanan.dart';
import '../model/ringkasan.dart';
import '../service/galat_api.dart';
import '../service/layanan_api.dart';

class PengirimAntrean {
  PengirimAntrean({
    required LayananApi layanan,
    required SumberLokalPesanan lokal,
  })  : _layanan = layanan,
        _lokal = lokal;

  final LayananApi _layanan;
  final SumberLokalPesanan _lokal;

  bool _sedangJalan = false;

  Future<Ringkasan> jalankan() async {
    if (_sedangJalan) {
      return const Ringkasan.kosong();
    }

    _sedangJalan = true;

    var terkirim = 0;
    var gagal = 0;
    var ditunda = 0;

    try {
      final antrean = await _lokal.ambilAntreanMenunggu();

      for (final item in antrean) {
        try {
          await _layanan.kirimPesanan(
            item.draft,
            kunciIdempoten: item.kunciIdempoten,
          );

          await _lokal.tandaiTerkirim(item.id);
          terkirim++;
        } on GagalJaringan {
          await _lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;
        } on GagalServer {
          await _lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;
        } on GagalApi catch (e) {
          await _lokal.tandaiGagal(item.id, e.pesan);
          gagal++;
        }
      }
    } finally {
      _sedangJalan = false;
    }

    return Ringkasan(
      terkirim: terkirim,
      gagal: gagal,
      ditunda: ditunda,
    );
  }
}
