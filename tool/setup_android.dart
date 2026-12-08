// Menyiapkan folder Android dan Web untuk AmeKey Store.
//
// Jalankan dari folder proyek (yang berisi pubspec.yaml):
//   dart run tool/setup_android.dart
//
// Skrip ini aman dijalankan berulang kali.
import 'dart:io';

const String _namaAplikasi = 'AmeKey Store';
const String _org = 'com.amekey';
const String _namaProyek = 'amekeystore';

final List<String> _perluManual = [];

Future<void> main(List<String> args) async {
  final tanpaFlutter = args.contains('--tanpa-flutter');

  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln(
      'pubspec.yaml tidak ditemukan. Jalankan dari folder proyek.',
    );
    exit(1);
  }

  if (!Directory('android').existsSync() || !Directory('web').existsSync()) {
    if (tanpaFlutter) {
      stderr.writeln(
        'Folder android/web tidak ada dan --tanpa-flutter dipakai.',
      );
      exit(1);
    }
    stdout.writeln('Membuat folder android dan web dengan flutter create...');
    final kode = await _jalankan('flutter', [
      'create',
      '--platforms=android,web',
      '--org',
      _org,
      '--project-name',
      _namaProyek,
      '.',
    ]);
    if (kode != 0) exit(kode);
  }

  _ubahManifest();
  _ubahAppGradle();
  _ubahWeb();

  if (File('lib/firebase_options.dart').readAsStringSync().contains("'ISI_")) {
    _perluManual.add(
      'Isi lib/firebase_options.dart (atau jalankan "flutterfire configure") '
      'untuk Android dan Web. Package name Android: "$_org.$_namaProyek".',
    );
  }

  if (!tanpaFlutter) {
    await _jalankan('flutter', ['pub', 'get']);
    await _jalankan('dart', ['run', 'flutter_launcher_icons']);
  }

  stdout.writeln('\nSelesai.');
  if (_perluManual.isNotEmpty) {
    stdout.writeln('\nYang masih perlu kamu kerjakan sendiri:');
    for (final catatan in _perluManual) {
      stdout.writeln('- $catatan');
    }
  }
}

Future<int> _jalankan(String perintah, List<String> argumen) async {
  final proses = await Process.start(
    perintah,
    argumen,
    mode: ProcessStartMode.inheritStdio,
    runInShell: true,
  );
  return proses.exitCode;
}

String _eol(String isi) => isi.contains('\r\n') ? '\r\n' : '\n';

void _ubahManifest() {
  const jalur = 'android/app/src/main/AndroidManifest.xml';
  final berkas = File(jalur);
  if (!berkas.existsSync()) {
    _perluManual.add('$jalur tidak ditemukan.');
    return;
  }
  var isi = berkas.readAsStringSync();
  final eol = _eol(isi);

  isi = isi.replaceFirst(
    RegExp(r'android:label="[^"]*"'),
    'android:label="$_namaAplikasi"',
  );

  // Manifest utama bawaan Flutter tidak memuat izin internet (hanya debug),
  // padahal APK release membutuhkannya untuk Firebase dan katalog produk.
  if (!isi.contains('android.permission.INTERNET')) {
    isi = isi.replaceFirst(
      '<application',
      '<uses-permission android:name="android.permission.INTERNET"/>$eol'
          '    <application',
    );
  }
  berkas.writeAsStringSync(isi);
  stdout.writeln(
    'AndroidManifest.xml: nama aplikasi dan izin internet diatur.',
  );
}

void _ubahAppGradle() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final berkas = kts.existsSync() ? kts : (groovy.existsSync() ? groovy : null);
  if (berkas == null) {
    _perluManual.add('android/app/build.gradle(.kts) tidak ditemukan.');
    return;
  }
  var isi = berkas.readAsStringSync();
  final modeKts = berkas.path.endsWith('.kts');

  // Firebase Auth dan Firestore terbaru membutuhkan minSdk 23.
  final polaMinSdk = RegExp(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion');
  if (polaMinSdk.hasMatch(isi)) {
    isi = isi.replaceAllMapped(
      polaMinSdk,
      (m) =>
          m.group(1) != null && !modeKts ? 'minSdkVersion 23' : 'minSdk = 23',
    );
  } else if (!RegExp(
    r'minSdk(Version)?\s*=?\s*(2[3-9]|[3-9]\d)',
  ).hasMatch(isi)) {
    _perluManual.add('Atur minSdk = 23 (atau lebih) di ${berkas.path}.');
  }

  berkas.writeAsStringSync(isi);
  stdout.writeln('${berkas.path}: minSdk diatur.');
}

void _ubahWeb() {
  final index = File('web/index.html');
  if (index.existsSync()) {
    var isi = index.readAsStringSync();
    isi = isi.replaceFirst(
      RegExp(r'<title>[^<]*</title>'),
      '<title>$_namaAplikasi</title>',
    );
    isi = isi.replaceFirstMapped(
      RegExp(r'(<meta name="apple-mobile-web-app-title" content=")[^"]*(")'),
      (m) => '${m.group(1)}$_namaAplikasi${m.group(2)}',
    );
    index.writeAsStringSync(isi);
  } else {
    _perluManual.add('web/index.html tidak ditemukan.');
  }

  final manifest = File('web/manifest.json');
  if (manifest.existsSync()) {
    var isi = manifest.readAsStringSync();
    isi = isi.replaceFirstMapped(
      RegExp(r'("name"\s*:\s*")[^"]*(")'),
      (m) => '${m.group(1)}$_namaAplikasi${m.group(2)}',
    );
    isi = isi.replaceFirstMapped(
      RegExp(r'("short_name"\s*:\s*")[^"]*(")'),
      (m) => '${m.group(1)}$_namaAplikasi${m.group(2)}',
    );
    manifest.writeAsStringSync(isi);
  }
  stdout.writeln('web/: judul dan nama aplikasi diatur.');
}
