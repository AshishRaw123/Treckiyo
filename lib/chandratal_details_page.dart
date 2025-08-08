import 'package:flutter/material.dart';
import 'payment_page.dart';

class ChandratalDetailsPage extends StatefulWidget {
  const ChandratalDetailsPage({super.key}); // ✅ Fixed constructor name

  @override
  State<ChandratalDetailsPage> createState() => _ChandratalDetailsPageState();
}

class _ChandratalDetailsPageState extends State<ChandratalDetailsPage> {
  int? _selectedBatchIndex;
  final List<String> _batchDates = [
    "20 Aug - 30 Aug",
    "15 Sep - 25 Sep",
    "1 Oct - 10 Oct",
    "22 Oct - 1 Nov"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FDF9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  child: Image.asset(
                    'assets/images/Chandratal.jpg',
                    width: double.infinity,
                    height: 340,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 45,
                  left: 10,
                  child: CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 76, 175, 80),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chandratal Lake',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12.5),
                    const Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.green, size: 18),
                        SizedBox(width: 6),
                        Text('6 days / 5 nights'),
                        SizedBox(width: 18),
                        Icon(Icons.place, color: Colors.redAccent, size: 18),
                        SizedBox(width: 6),
                        Text('Uttarakhand'),
                        Spacer(),
                        Text(
                          '₹8,000',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 25),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Route", style: TextStyle(color: Colors.black54)),
                            SizedBox(height: 8),
                            Text("Batal to Chandratal Lake"),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Difficulty", style: TextStyle(color: Colors.black54)),
                            SizedBox(height: 6),
                            Text("Moderate"),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Max Altitude", style: TextStyle(color: Colors.black54)),
                            SizedBox(height: 4),
                            Text("4300 m"),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Distance", style: TextStyle(color: Colors.black54)),
                            SizedBox(height: 4),
                            Text("14 km"),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 40),
                    const Text(
                      "Available Batches",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildBatch(_batchDates[0], index: 0, isFull: false),
                        _buildBatch(_batchDates[1], index: 1, isFull: true),
                        _buildBatch(_batchDates[2], index: 2, isFull: false),
                        _buildBatch(_batchDates[3], index: 3, isFull: false),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedBatchIndex != null
                              ? const Color.fromARGB(255, 47, 150, 50)
                              : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _selectedBatchIndex != null
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentPage(
                                      trekName: 'Chandratal Lake',
                                      location: 'Uttarakhand',
                                      date: _batchDates[_selectedBatchIndex!],
                                      amount: 8000, // ✅ Updated to match displayed price
                                    ),
                                  ),
                                );
                              }
                            : null,
                        child: const Text(
                          "Book Now",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatch(String date, {required int index, required bool isFull}) {
    final bool isSelected = _selectedBatchIndex == index;

    return GestureDetector(
      onTap: () {
        if (!isFull) {
          setState(() {
            _selectedBatchIndex = isSelected ? null : index;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isFull
              ? Colors.red.shade100
              : (isSelected ? Colors.green.shade200 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isFull
                ? Colors.red
                : (isSelected ? Colors.green : Colors.transparent),
          ),
        ),
        child: Text(
          date + (isFull ? " (Full)" : " (Open)"),
          style: TextStyle(
            color: isFull
                ? Colors.red
                : (isSelected ? Colors.green.shade900 : Colors.black87),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
