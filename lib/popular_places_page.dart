import 'package:flutter/material.dart';
import 'rudranath_details_page.dart';
import 'chandratal_details_page.dart';
import 'jim_corbett_details_page.dart';
import 'rajaji_details_page.dart';
import 'kedarnath_details_page.dart';
import 'badrinath_details_page.dart';

class PopularPlacesPage extends StatelessWidget {
  const PopularPlacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Popular Places')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _VerticalPlaceCard(
            title: 'Rudranath Trek',
            location: 'Uttarakhand',
            assetImage: 'assets/images/rudranath.jpg',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RudranathDetailsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _VerticalPlaceCard(
            title: 'Chandratal Lake',
            location: 'Uttarakhand',
            assetImage: 'assets/images/Chandratal.jpg',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChandratalDetailsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _VerticalPlaceCard(
            title: 'Jim Corbett National Park',
            location: 'Uttarakhand',
            assetImage: 'assets/images/jim.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JimCorbettDetailsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _VerticalPlaceCard(
            title: 'Rajaji National Park',
            location: 'Uttarakhand',
            assetImage: 'assets/images/raj.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RajajiDetailsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _VerticalPlaceCard(
            title: 'Kedarnath Temple',
            location: 'Uttarakhand',
            assetImage: 'assets/images/ked.jpg',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KedarnathDetailsPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _VerticalPlaceCard(
            title: 'Badrinath Temple',
            location: 'Uttarakhand',
            assetImage: 'assets/images/bad.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BadrinathDetailsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VerticalPlaceCard extends StatelessWidget {
  final String title;
  final String location;
  final String assetImage;
  final VoidCallback onTap;

  const _VerticalPlaceCard({
    required this.title,
    required this.location,
    required this.assetImage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Image.asset(
                assetImage,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Color.fromARGB(255, 187, 42, 42),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 187, 118, 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
