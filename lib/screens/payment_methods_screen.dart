import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Payment Methods',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildPaymentCard('Visa', '**** **** **** 4242', 'Valid 12/26', true),
          const SizedBox(height: 16),
          _buildPaymentCard(
            'Mastercard',
            '**** **** **** 5555',
            'Valid 08/25',
            false,
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Card feature coming soon!')),
              );
            },
            icon: const Icon(Icons.add, color: Color(0xFF5624D0)),
            label: const Text(
              'Add New Payment Method',
              style: TextStyle(color: Color(0xFF5624D0)),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF5624D0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(
    String type,
    String number,
    String expiry,
    bool isDefault,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDefault ? const Color(0xFF5624D0) : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                type,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              if (isDefault)
                const Chip(
                  label: Text(
                    'Default',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  backgroundColor: Color(0xFF5624D0),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            number,
            style: GoogleFonts.inter(fontSize: 16, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          Text(
            expiry,
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
