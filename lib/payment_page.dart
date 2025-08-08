import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PaymentPage extends StatefulWidget {
  final String trekName;
  final String location;
  final String date;
  final int amount;

  const PaymentPage({
    super.key,
    required this.trekName,
    required this.location,
    required this.date,
    required this.amount,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const String upiId = 'rawatashish7806-1@okicici';
  static const String name = 'Ashish Rawat';
  bool isSubmitting = false;
  late final String upiUrl;

  @override
  void initState() {
    super.initState();
    upiUrl = 'upi://pay?pa=$upiId&pn=$name&am=${widget.amount}&cu=INR&tn=${widget.trekName} Booking';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UPI Payment'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('${widget.trekName} Booking', 
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            QrImageView(
              data: upiUrl,
              size: 220,
            ),
            const SizedBox(height: 16),
            Text('Scan this QR using any UPI App.\n₹${widget.amount} will be auto-filled.', 
              textAlign: TextAlign.center),
            const SizedBox(height: 20),
            const Text('UPI ID: $upiId', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _copyUpiId(context),
              icon: const Icon(Icons.copy),
              label: const Text('Copy UPI ID'),
            ),
            const SizedBox(height: 35),
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle_outline),
              label: Text('I Have Paid ₹${widget.amount}', 
                style: const TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 80),
              ),
              onPressed: () => _showVerificationDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  void _copyUpiId(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: upiId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('UPI ID copied')),
    );
  }

  void _showVerificationDialog(BuildContext context) {
    final txnController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Verify Payment'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Enter 12-digit UPI Transaction ID:'),
                const SizedBox(height: 10),
                TextField(
                  controller: txnController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: const InputDecoration(
                    hintText: '123456789012',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isSubmitting ? null : () async {
                  final txnId = txnController.text.trim();
                  if (txnId.length != 12) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter 12-digit Transaction ID')),
                    );
                    return;
                  }

                  setState(() => isSubmitting = true);
                  try {
                    await _submitPayment(txnId);
                    if (context.mounted) {
                      Navigator.of(context).pop(); // Close dialog
                      if (context.mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/', 
                          (route) => false,
                        );
                      }
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Payment failed: ${e.toString()}')),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() => isSubmitting = false);
                    }
                  }
                },
                child: isSubmitting
                    ? const CircularProgressIndicator()
                    : const Text('Submit'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submitPayment(String txnId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in');

    await FirebaseFirestore.instance.collection('payments').add({
      'transactionId': txnId,
      'userId': user.uid,
      'trekName': widget.trekName,
      'location': widget.location,
      'date': widget.date,
      'amount': widget.amount,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'success', // Changed from 'pending' to 'success'
    });
  }
}