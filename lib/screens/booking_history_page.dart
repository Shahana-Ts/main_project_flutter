import 'package:flutter/material.dart';

class BookingHistoryPage extends StatelessWidget {
  const BookingHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking History'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          BookingCard(
            tutorName: 'Mr. John',
            subject: 'Flutter Development',
            date: '25-01-2026',
            time: '10:00 AM',
            status: 'Confirmed',
          ),
          BookingCard(
            tutorName: 'Ms. Anna',
            subject: 'Python Programming',
            date: '28-01-2026',
            time: '02:00 PM',
            status: 'Completed',
          ),
          BookingCard(
            tutorName: 'Mr. Alex',
            subject: 'Web Development',
            date: '30-01-2026',
            time: '04:00 PM',
            status: 'Pending',
          ),
        ],
      ),
    );
  }
}

/* ---------------- BOOKING CARD ---------------- */

class BookingCard extends StatelessWidget {
  final String tutorName;
  final String subject;
  final String date;
  final String time;
  final String status;

  const BookingCard({
    super.key,
    required this.tutorName,
    required this.subject,
    required this.date,
    required this.time,
    required this.status,
  });

  Color getStatusColor() {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Completed':
        return Colors.blue;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subject,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text('Tutor: $tutorName'),
            Text('Date: $date'),
            Text('Time: $time'),

            const SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: Chip(
                label: Text(
                  status,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: getStatusColor(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
