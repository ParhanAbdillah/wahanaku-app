import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  bool isScanning = true;

  // Fungsi untuk memvalidasi tiket di Firestore
  Future<void> _handleScan(String code) async {
    if (!isScanning) return;
    setState(() => isScanning = false);

    try {
      // 1. Cari dokumen di koleksi 'bookings' berdasarkan ID yang ada di QR
      DocumentSnapshot bookingDoc = await FirebaseFirestore.instance
          .collection('bookings')
          .doc(code)
          .get();

      if (bookingDoc.exists) {
        Map<String, dynamic> data = bookingDoc.data() as Map<String, dynamic>;
        bool isUsed = data['isUsed'] ?? false;
        String status = data['status'] ?? "";

        // 2. Cek apakah tiket masih AKTIF dan belum digunakan
        if (!isUsed && status == "AKTIF") {
          // TIKET VALID: Update ke database
          await bookingDoc.reference.update({
            'isUsed': true,
            'status': 'SELESAI',
          });

          _showResultDialog(
            success: true,
            title: "Scan Berhasil",
            message: "Tiket valid untuk wahana: ${data['rideName']}\nJumlah: ${data['people']} orang.",
          );
        } else {
          // TIKET SUDAH DIGUNAKAN
          _showResultDialog(
            success: false,
            title: "Tiket Tidak Valid",
            message: "Tiket ini sudah digunakan atau statusnya sudah SELESAI.",
          );
        }
      } else {
        // ID TIDAK DITEMUKAN DI DATABASE
        _showResultDialog(
          success: false,
          title: "Gagal",
          message: "Data tiket tidak ditemukan di sistem. Pastikan QR Code benar.",
        );
      }
    } catch (e) {
      _showResultDialog(
        success: false,
        title: "Error",
        message: "Terjadi kesalahan koneksi: $e",
      );
    }
  }

  void _showResultDialog({required bool success, required String title, required String message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: success ? Colors.green : Colors.red,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => isScanning = true); // Mulai scan lagi
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Tiket"), backgroundColor: const Color(0xFFFF8C42)),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _handleScan(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          // Overlay kotak scanner
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 4),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}