class Ride {
  final String id;
  final String nama;
  final String image;
  final String description;
  final String duration;
  final int price;
  final List<String> safetyRules; // Field baru

  Ride({
    required this.id,
    required this.nama,
    required this.image,
    required this.description,
    required this.duration,
    required this.price,
    required this.safetyRules,
  });

  factory Ride.fromFirestore(Map<String, dynamic> data, String id) {
    return Ride(
      id: id,
      nama: data['nama'] ?? '',
      image: data['image'] ?? '',
      description: data['description'] ?? '',
      duration: data['duration'] ?? '',
      price: data['price'] ?? 0,
      // Mengambil list dari Firestore, jika kosong beri list default
      safetyRules: List<String>.from(data['safetyRules'] ?? [
        'Ikuti instruksi petugas',
        'Pastikan fisik dalam kondisi fit'
      ]),
    );
  }
}