
import '../kunci_idempoten.dart';
import '../lokal/sumber_lokal_pesanan.dart';
import '../model/draft_pesanan.dart';
import '../model/hasil_kirim.dart';
import '../service/galat_api.dart';
import '../service/layanan_api.dart';
import 'repositori_pesanan.dart';

class RepositoriPesananApi implements RepositoriPesanan {
  RepositoriPesananApi({
    required this.layanan,
    required this.lokal,
  });

  final LayananApi layanan;
  final SumberLokalPesanan lokal;

  @override
  Future<HasilKirim> buatPesanan(DraftPesanan draft) async {
    final kunci = buatKunciIdempoten();

    try {
      final pesanan = await layanan.kirimPesanan(
        draft,
        kunciIdempoten: kunci,
      );

      return HasilKirim.terkirim(pesanan);
    } on GagalJaringan {
      await lokal.antrekan(
        kunci: kunci,
        draft: draft,
      );

      return HasilKirim.diantrekan();
    }

    // Galat validasi, konflik, dan server tidak dimasukkan antrean.
  }
}
