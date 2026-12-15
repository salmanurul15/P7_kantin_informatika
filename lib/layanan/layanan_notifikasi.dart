import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

final kunciNavigasi = GlobalKey<NavigatorState>();
final kunciSnackbar = GlobalKey<ScaffoldMessengerState>();

Future<String?> siapkanNotifikasi() async {
  final fcm = FirebaseMessaging.instance;

  // Meminta izin notifikasi
  final izin = await fcm.requestPermission();

  if (izin.authorizationStatus == AuthorizationStatus.denied) {
    debugPrint('Izin notifikasi ditolak');
    return null;
  }

  // Mengambil token FCM
  // ignore: deprecated_member_use
  final token = await fcm.getToken();

  debugPrint('TOKEN FCM: $token');
  final pengaturan = await fcm.getNotificationSettings();
  debugPrint('STATUS IZIN FCM: ${pengaturan.authorizationStatus}');

  return token;
}

void dengarkanNotifikasi() {
  debugPrint('LISTENER FCM AKTIF');

  // 1. Aplikasi sedang dibuka
  FirebaseMessaging.onMessage.listen((pesan) {
    debugPrint('PESAN FCM DITERIMA: ${pesan.data}');
    debugPrint('ISI NOTIFIKASI: ${pesan.notification?.body}');

    kunciSnackbar.currentState?.showSnackBar(
      SnackBar(content: Text(pesan.notification?.body ?? '')),
    );
  });

  // 2. Notifikasi diketuk saat aplikasi di latar
  FirebaseMessaging.onMessageOpenedApp.listen(_bukaPesanan);

  // 3. Notifikasi diketuk saat aplikasi tertutup
  FirebaseMessaging.instance.getInitialMessage().then((pesan) {
    if (pesan != null) {
      _bukaPesanan(pesan);
    }
  });
}

void _bukaPesanan(RemoteMessage pesan) {
  final id = pesan.data['id_pesanan'];

  kunciNavigasi.currentState?.pushNamed('/pesanan', arguments: id);
}
