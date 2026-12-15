
import 'package:flutter/services.dart';

const String _alamatServerOnline =
    'https://lkm-kantin-backend.shinboyman28.workers.dev';

final String alamatDasar = switch (appFlavor) {
  'dev' => _alamatServerOnline,
  'prod' => _alamatServerOnline,
  _ => _alamatServerOnline,
};
