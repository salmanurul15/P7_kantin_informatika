
class Pesanan {
  const Pesanan({
    required this.id,
    required this.namaPembeli,
    required this.total,
    required this.dibuatPada,
    required this.item,
    this.catatan,
  });

  final int id;
  final String namaPembeli;
  final int total;
  final String? catatan;
  final DateTime dibuatPada;
  final List<ItemPesanan> item;

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(
      id: json['id'] as int,
      namaPembeli: json['nama_pembeli'] as String,
      total: json['total'] as int,
      catatan: json['catatan'] as String?,
      dibuatPada: DateTime.parse(json['dibuat_pada'] as String),
      item: (json['item'] as List<dynamic>)
          .map((e) => ItemPesanan.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }
}

class ItemPesanan {
  const ItemPesanan({
    required this.menuId,
    required this.porsi,
  });

  final int menuId;
  final int porsi;

  factory ItemPesanan.fromJson(Map<String, dynamic> json) {
    return ItemPesanan(
      menuId: json['menu_id'] as int,
      porsi: json['porsi'] as int,
    );
  }
}
