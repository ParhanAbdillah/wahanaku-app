import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking_model.dart';
import '../models/ride_model.dart';
import 'payment_page.dart';

class RideDetailPage extends StatefulWidget {
  final Ride ride;

  const RideDetailPage({super.key, required this.ride});

  @override
  State<RideDetailPage> createState() => _RideDetailPageState();
}

class _RideDetailPageState extends State<RideDetailPage> {
  DateTime? selectedDate;
  String selectedTime = '';
  int peopleCount = 1;

  final List<String> timeSlots = [
    '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00'
  ];

  void _navigateToPayment(int total) {
    if (selectedDate == null || selectedTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih tanggal dan jam dulu ya!")),
      );
      return;
    }

    final data = BookingData(
      ride: widget.ride,
      date: DateFormat('dd MMMM yyyy').format(selectedDate!),
      time: selectedTime,
      people: peopleCount,
      totalPrice: total,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentPage(bookingData: data)),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    int totalPrice = widget.ride.price * peopleCount;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderImage(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: Column(
                  children: [
                    _buildInfoCard(),
                    const SizedBox(height: 20),
                    _buildBookingForm(),
                    const SizedBox(height: 20),
                    _buildSafetyInfo(), // Sekarang sudah dinamis dari Firestore
                    const SizedBox(height: 20),
                    _buildPriceSummary(totalPrice),
                    const SizedBox(height: 24),
                    _buildOrderButton(totalPrice),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Stack(
      children: [
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(widget.ride.image),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Colors.black.withOpacity(0.3), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          top: 50,
          left: 20,
          child: IconButton(
            icon: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.arrow_back, color: Colors.black),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.ride.nama,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          const SizedBox(height: 8),
          Text(
            widget.ride.description,
            style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 15),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.timer_outlined, size: 20, color: Color(0xFF0A7EA4)),
              const SizedBox(width: 6),
              Text(
                widget.ride.duration,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                "Rp ${NumberFormat('#,###', 'id_ID').format(widget.ride.price)}/orang",
                style: const TextStyle(color: Color(0xFF0A7EA4), fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBookingForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Detail Pemesanan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
          const SizedBox(height: 20),
          const Text("Pilih Tanggal", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Color(0xFF0A7EA4), size: 20),
                  const SizedBox(width: 12),
                  Text(
                    selectedDate == null ? "Pilih Tanggal" : DateFormat('dd MMMM yyyy').format(selectedDate!),
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text("Pilih Jam", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: timeSlots.length,
            itemBuilder: (context, index) {
              String time = timeSlots[index];
              bool isSelected = selectedTime == time;
              return InkWell(
                onTap: () => setState(() => selectedTime = time),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: isSelected 
                      ? const LinearGradient(colors: [Color(0xFF0A7EA4), Color(0xFF40E0D0)])
                      : null,
                    color: isSelected ? null : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    time,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 25),
          const Text("Jumlah Orang", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => setState(() => peopleCount > 1 ? peopleCount-- : null),
                icon: const Icon(Icons.remove_circle, color: Colors.grey, size: 32),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text("$peopleCount", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black)),
                    const Text("orang", style: TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => peopleCount++),
                icon: const Icon(Icons.add_circle, color: Color(0xFF0A7EA4), size: 32),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSafetyInfo() {
    // Mengecek apakah ada data safetyRules dari Firestore
    final rules = widget.ride.safetyRules;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: Colors.blue, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Informasi Keselamatan", 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)
                ),
                const SizedBox(height: 8),
                // Membuat list point secara dinamis berdasarkan data Firestore
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: rules.isEmpty 
                    ? [const Text("Ikuti prosedur keselamatan yang berlaku.")]
                    : rules.map((rule) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          "• $rule", 
                          style: const TextStyle(color: Colors.black87, height: 1.4, fontSize: 13)
                        ),
                      )).toList(),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPriceSummary(int total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0A7EA4), Color(0xFF40E0D0)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xFF0A7EA4).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Pembayaran", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              Text(
                "Rp ${NumberFormat('#,###', 'id_ID').format(total)}",
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderButton(int total) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: const Color(0xFFFF8C42).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
        ]
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _navigateToPayment(total),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF8C42),
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          child: const Text("Lanjut ke Pembayaran", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
    );
  }
}