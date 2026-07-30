import 'dart:convert'; // Diperlukan untuk memproses JSON alamat
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart'
    as http; // Diperlukan untuk request REST API Alamat
import '../services/location_service.dart';
import 'invoice_page.dart';

class CheckoutPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  final int jumlah;
  final String? orderId; // Menerima parameter ID Draf pesanan
  const CheckoutPage({
    super.key,
    required this.produk,
    required this.jumlah,
    this.orderId,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();

  double? _lat;
  double? _lng;
  bool _isGettingLocation = false;
  bool _isSubmitting = false;

  String _selectedPaymentMethod = "E-Wallet";
  String _selectedBank = "BCA";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Memuat data default pengguna dan mengambil alamat jika sebelumnya sudah tersimpan di draf
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data() as Map<String, dynamic>;
          setState(() {
            _namaController.text = data['nama'] ?? '';
            _teleponController.text = data['telepon'] ?? '';
          });
        }

        // Jika dipanggil dari rute "Lanjutkan Pembayaran", muat alamat draf sebelumnya
        if (widget.orderId != null) {
          final draftDoc = await FirebaseFirestore.instance
              .collection('orders')
              .doc(widget.orderId)
              .get();
          if (draftDoc.exists && mounted) {
            final draftData = draftDoc.data() as Map<String, dynamic>;
            setState(() {
              if (draftData['alamat'] != null &&
                  draftData['alamat'].toString().isNotEmpty) {
                _alamatController.text = draftData['alamat'];
              }
            });
          }
        }
      } catch (e) {
        // Abaikan
      }
    }
  }

  // Fungsi pengambilan koordinat GPS dan konversi alamat otomatis (Reverse Geocoding)
  Future<void> _ambilLokasiGps() async {
    setState(() {
      _isGettingLocation = true;
    });
    try {
      // 1. Dapatkan Koordinat Satelit GPS HP Anda
      Position position = await LocationService.getCurrentLocation();
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });

      // 2. Hubungi REST API OpenStreetMap Nominatim untuk Menerjemahkan Koordinat Menjadi Alamat
      final url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1",
      );
      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'serkom_application', // Mengamankan agen pengguna agar tidak diblokir server
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final String alamatOtomatis =
            decoded['display_name'] ?? 'Alamat tidak ditemukan';

        setState(() {
          _alamatController.text =
              alamatOtomatis; // Otomatis mengisi kolom input alamat pengiriman
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi GPS & alamat otomatis berhasil didapatkan!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mendapatkan lokasi: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  // Widget Pemilih Metode Pembayaran Utama
  Widget _buildPaymentMethodSelector() {
    final List<String> methods = ["E-Wallet", "Transfer Bank", "QRIS"];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: methods.map((method) {
        bool isSelected = _selectedPaymentMethod == method;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedPaymentMethod = method;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFC68B59) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFC68B59)
                      : const Color(0xFFD7CCC8),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFC68B59).withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Column(
                children: [
                  Icon(
                    method == "E-Wallet"
                        ? Icons.account_balance_wallet_outlined
                        : method == "Transfer Bank"
                        ? Icons.account_balance_outlined
                        : Icons.qr_code_scanner_outlined,
                    color: isSelected ? Colors.white : const Color(0xFF4E342E),
                    size: 20,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    method,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF4E342E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // SUB-MENU SELEKTOR PILIHAN BANK
  Widget _buildBankSelector() {
    if (_selectedPaymentMethod != "Transfer Bank") return const SizedBox();
    final List<String> banks = ["BCA", "Mandiri", "BRI"];

    return Padding(
      padding: const EdgeInsets.only(top: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Pilih Bank Transfer",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4E342E),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: banks.map((bank) {
              bool isSelected = _selectedBank == bank;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedBank = bank;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFC68B59) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFC68B59)
                          : const Color(0xFFD7CCC8),
                    ),
                  ),
                  child: Text(
                    bank,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF4E342E),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isPrice = false,
    bool isLong = false,
  }) {
    return Row(
      crossAxisAlignment: isLong
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: isPrice
                  ? const Color(0xFFC68B59)
                  : const Color(0xFF4E342E),
              fontWeight: FontWeight.bold,
            ),
            maxLines: isLong ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _kirimPesanan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_lat == null || _lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan klik Ambil GPS terlebih dahulu!'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    int totalHarga = widget.produk['harga'] * widget.jumlah;
    String detailPembayaran = _selectedPaymentMethod;
    String rekening = "-";

    if (_selectedPaymentMethod == "Transfer Bank") {
      detailPembayaran = "Transfer Bank ($_selectedBank)";
      if (_selectedBank == "BCA") {
        rekening = "BCA - 8001234567 a/n Toko Roti Kakak";
      } else if (_selectedBank == "Mandiri") {
        rekening = "Mandiri - 123000987654 a/n Toko Roti Kakak";
      } else {
        rekening = "BRI - 001201000345301 a/n Toko Roti Kakak";
      }
    } else if (_selectedPaymentMethod == "E-Wallet") {
      detailPembayaran = "E-Wallet (OVO)";
      rekening = "OVO - 081234567890 a/n Toko Roti Kakak";
    } else {
      detailPembayaran = "QRIS (Gopay)";
      rekening = "QRIS Code a/n Toko Roti Kakak";
    }

    try {
      if (widget.orderId != null) {
        await FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .update({
              'nama_pelanggan': _namaController.text.trim(),
              'telepon': _teleponController.text.trim(),
              'alamat': _alamatController.text.trim(),
              'latitude': _lat,
              'longitude': _lng,
              'metode_pembayaran': _selectedPaymentMethod,
              'detail_pembayaran': detailPembayaran,
              'rekening_pembayaran': rekening,
              'status_pembayaran': 'Sudah Dibayar',
            });
      } else {
        await FirebaseFirestore.instance.collection('orders').add({
          'user_id': FirebaseAuth.instance.currentUser?.uid,
          'nama_pelanggan': _namaController.text.trim(),
          'telepon': _teleponController.text.trim(),
          'alamat': _alamatController.text.trim(),
          'nama_produk': widget.produk['nama'],
          'harga_produk': widget.produk['harga'],
          'gambar_produk': widget.produk['gambar'],
          'jumlah': widget.jumlah,
          'total_harga': totalHarga,
          'latitude': _lat,
          'longitude': _lng,
          'metode_pembayaran': _selectedPaymentMethod,
          'detail_pembayaran': detailPembayaran,
          'rekening_pembayaran': rekening,
          'status_pembayaran': 'Sudah Dibayar',
          'tanggal_pesan': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: const Color(0xFFFFF8F0),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Color(0xFFC68B59),
                  child: Icon(Icons.check, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Pesanan Berhasil!",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4E342E),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryRow("Roti", widget.produk['nama']),
                      const SizedBox(height: 6),
                      _buildSummaryRow("Jumlah", "${widget.jumlah} pcs"),
                      const SizedBox(height: 6),
                      _buildSummaryRow(
                        "Total Bayar",
                        "Rp $totalHarga",
                        isPrice: true,
                      ),
                      const SizedBox(height: 6),
                      _buildSummaryRow("Bayar Via", detailPembayaran),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InvoicePage(
                          orderData: {
                            'nama_pelanggan': _namaController.text.trim(),
                            'telepon': _teleponController.text.trim(),
                            'alamat': _alamatController.text.trim(),
                            'nama_produk': widget.produk['nama'],
                            'harga_produk': widget.produk['harga'],
                            'jumlah': widget.jumlah,
                            'total_harga': totalHarga,
                            'latitude': _lat,
                            'longitude': _lng,
                            'detail_pembayaran': detailPembayaran,
                            'rekening_pembayaran': rekening,
                          },
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC68B59),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    minimumSize: const Size.fromHeight(45),
                  ),
                  child: const Text(
                    "Selesai",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengirim pesanan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalHarga = widget.produk['harga'] * widget.jumlah;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Detail Pembayaran",
          style: TextStyle(
            color: Color(0xFF4E342E),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pesanan Roti",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.produk['nama'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4E342E),
                            ),
                          ),
                          Text(
                            "Rp ${widget.produk['harga']} x ${widget.jumlah}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Bayar",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4E342E),
                            ),
                          ),
                          Text(
                            "Rp $totalHarga",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC68B59),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                "Informasi Pengiriman",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 10),
              _buildFormInput(_namaController, "Nama Lengkap"),
              const SizedBox(height: 12),
              _buildFormInput(_teleponController, "No. Telepon/WA"),
              const SizedBox(height: 12),
              _buildFormInput(
                _alamatController,
                "Alamat Rumah Lengkap",
                maxLines: 2,
              ),
              const SizedBox(height: 15),

              ElevatedButton.icon(
                onPressed: _isGettingLocation ? null : _ambilLokasiGps,
                icon: const Icon(Icons.my_location),
                label: Text(
                  _isGettingLocation
                      ? "Membaca GPS..."
                      : "Dapatkan Koordinat GPS Rumah",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4E342E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              if (_lat != null && _lng != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    "Koordinat Anda: $_lat, $_lng",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 25),

              // PILIHAN METODE PEMBAYARAN KUSTOM
              const Text(
                "Pilih Metode Pembayaran",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 10),
              _buildPaymentMethodSelector(),
              _buildBankSelector(),
              const SizedBox(height: 35),

              ElevatedButton(
                onPressed: _isSubmitting ? null : _kirimPesanan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC68B59),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Center(
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Konfirmasi Data & Bayar",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormInput(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8D6E63)),
        filled: true,
        fillColor: Colors.white,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFC68B59), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFD7CCC8)),
        ),
      ),
      validator: (v) => v!.isEmpty ? '$label tidak boleh kosong' : null,
    );
  }
}
