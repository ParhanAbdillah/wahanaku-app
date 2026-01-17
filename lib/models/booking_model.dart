import 'ride_model.dart';

class BookingData {
  final Ride ride;
  final String date;
  final String time;
  final int people;
  final int totalPrice;

  BookingData({
    required this.ride,
    required this.date,
    required this.time,
    required this.people,
    required this.totalPrice,
  });
}