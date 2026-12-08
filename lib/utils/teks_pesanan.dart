import '../models/pesanan.dart';
import 'format.dart';

/// Mengubah nomor HP lokal (08...) menjadi format internasional (628...).
String normalisasiNomor(String hp) {
  var angka = hp.replaceAll(RegExp(r'[^0-9]'), '');
  if (angka.startsWith('0')) angka = '62${angka.substring(1)}';
  return angka;
}

/// Teks detail pesanan yang dikirim ke WhatsApp toko.
String teksPesananWa(Pesanan p) {
  final b =
      StringBuffer()
        ..writeln('Halo AmeKey Store, saya ingin menanyakan pesanan saya.')
        ..writeln()
        ..writeln('No. pesanan: ${p.nomorPesanan}')
        ..writeln('Tanggal: ${formatTanggalJam(p.tanggal)}')
        ..writeln('Produk:');
  for (final item in p.items) {
    final bentuk = item.bentuk.isEmpty ? '' : ', ${item.bentuk}';
    b.writeln(
      '- ${item.jumlah}x ${item.nama} (${item.warna}$bentuk) '
      '${formatRupiah(item.subtotal)}',
    );
  }
  b
    ..writeln('Total: ${formatRupiah(p.total)}')
    ..writeln('Pembayaran: ${p.metodeBayar} (${p.statusBayar})')
    ..writeln('Penerima: ${p.namaPenerima} / ${p.noHp}')
    ..writeln('Alamat: ${p.alamat}');
  if (p.catatanCustom.isNotEmpty) {
    b.writeln('Catatan custom: ${p.catatanCustom}');
  }
  if (p.jadwal != null) {
    b.writeln('Tanggal diinginkan: ${formatTanggal(p.jadwal!)}');
  }
  return b.toString().trimRight();
}
