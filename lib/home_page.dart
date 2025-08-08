import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'popular_places_page.dart';
import 'rudranath_details_page.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'chandratal_details_page.dart';
import 'jim_corbett_details_page.dart';
import 'rajaji_details_page.dart';
import 'kedarnath_details_page.dart';
import 'badrinath_details_page.dart';





void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Treckiyo',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const HomePage(),
      routes: {
        '/places': (context) => const PopularPlacesPage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late VideoPlayerController _controller;
  int selectedCategory = 0; // 0=Mountain, 1=Forest, 2=Temple

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/header_video.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleCategoryChange(int index) {
    setState(() {
      selectedCategory = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // HEADER SECTION
          Container(
            height: MediaQuery.of(context).size.height * 0.358,
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_controller.value.isInitialized)
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  )
                else
                  const Center(child: CircularProgressIndicator()),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 21),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.logout, color: Color.fromARGB(255, 200, 41, 41)),
                            onPressed: () => _showSignOutDialog(context),
                          ),
                        ],
                      ),
                      const Spacer(),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 35,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                          children: [
                            TextSpan(
                              text: ' Camp with ',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'peace\n',
                              style: TextStyle(color: Color.fromARGB(255, 172, 94, 25)),
                            ),
                            TextSpan(
                              text: ' of mind',
                              style: TextStyle(color: Color.fromARGB(255, 172, 94, 25)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // BODY SECTION
          Expanded(
            child: Container(
              color: const Color(0xFFE8F5E9),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 16, bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CategoriesSection(
                      selectedIndex: selectedCategory,
                      onCategoryChanged: _handleCategoryChange,
                    ),
                    const SizedBox(height: 16),
                    _PopularPlacesSection(
                      selectedCategory: selectedCategory,
                      onSeeMore: () => Navigator.pushNamed(context, '/places'),
                    ),
                    const SizedBox(height: 16),
                    const _MyScheduleSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSignOutDialog(BuildContext context) async {
    if (!context.mounted) return;

    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (shouldSignOut == true) {
      try {
        await FirebaseAuth.instance.signOut();
        if (!context.mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: ${e.toString()}')),
        );
      }
    }
  }
}



class _CategoriesSection extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onCategoryChanged;

  const _CategoriesSection({
    required this.selectedIndex,
    required this.onCategoryChanged,
  });

  final categories = const [
    {'name': 'Mountain', 'icon': Icons.landscape},
    {'name': 'Forest', 'icon': Icons.forest},
    {'name': 'Temple', 'icon': Icons.account_balance},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: categories.asMap().entries.map((entry) {
              final index = entry.key;
              final cat = entry.value;
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  avatar: Icon(
                    cat['icon'] as IconData,
                    size: 20,
                    color: selectedIndex == index ? Colors.white : Colors.black87,
                  ),
                  label: Text(
                    cat['name'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      color: selectedIndex == index ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  selected: selectedIndex == index,
                  selectedColor: const Color(0xFF2E7D32),
                  backgroundColor: Colors.grey.shade200,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  onSelected: (_) => onCategoryChanged(index),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _PopularPlacesSection extends StatelessWidget {
  final int selectedCategory;
  final VoidCallback onSeeMore;

  const _PopularPlacesSection({
    required this.selectedCategory,
    required this.onSeeMore,
  });

  final mountainPlaces = const [
    {
      'title': 'Rudranath Trek',
      'location': 'Uttarakhand',
      'image': 'assets/images/rudranath.jpg'
    },
    {
      'title': 'Chandratal Lake',
      'location': 'Uttarakhand',
      'image': 'assets/images/Chandratal.jpg'
    },
  ];

  final forestPlaces = const [
    {
      'title': 'Jim Corbett National Park',
      'location': 'Uttarakhand',
      'image': 'assets/images/jim.png'
    },
    {
      'title': 'Rajaji National Park',
      'location': 'Uttarakhand',
      'image': 'assets/images/raj.png'
    },
  ];

  final templePlaces = const [
    {
      'title': 'Kedarnath Temple',
      'location': 'Uttarakhand',
      'image': 'assets/images/ked.jpg'
    },
    {
      'title': 'Badrinath Temple',
      'location': 'Uttarakhand',
      'image': 'assets/images/bad.png'
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> currentPlaces;
    
    switch (selectedCategory) {
      case 0:
        currentPlaces = mountainPlaces;
        break;
      case 1:
        currentPlaces = forestPlaces;
        break;
      case 2:
        currentPlaces = templePlaces;
        break;
      default:
        currentPlaces = mountainPlaces;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 4, 21, 0),
      height: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Most popular places',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onSeeMore,
                child: const Text(
                  'See more', 
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: currentPlaces.map((place) {
                return _PlaceCard(
                  title: place['title']!,
                  location: place['location']!,
                  assetImage: place['image']!,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final String title;
  final String location;
  final String assetImage;

  const _PlaceCard({
    required this.title,
    required this.location,
    required this.assetImage,
  });

 @override
Widget build(BuildContext context) {
  return GestureDetector(
    onTap: () {
      if (title == 'Rudranath Trek') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RudranathDetailsPage()),
        );
      } else if (title == 'Chandratal Lake') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChandratalDetailsPage()),
        );
      } else if (title == 'Jim Corbett National Park') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const JimCorbettDetailsPage()),
        );
      } else if (title == 'Rajaji National Park') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RajajiDetailsPage()),
        );
      } else if (title == 'Kedarnath Temple') {
        Navigator.push(
         context,
         MaterialPageRoute(builder: (_) => const KedarnathDetailsPage()),
        );
      } else if (title == 'Badrinath Temple') {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const BadrinathDetailsPage()),
  );
}
    },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.asset(
                assetImage,
                height: 220,
                width: 200,
                fit: BoxFit.cover,
              ),
              Positioned(
                left: 10,
                bottom: 31,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 211, 211, 35),
                        fontSize: 16,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color.fromARGB(255, 176, 21, 21), size: 20),
                        const SizedBox(width: 5),
                        Text(location, style: const TextStyle(color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _MyScheduleSection extends StatelessWidget {
  const _MyScheduleSection();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildSignInPrompt(context);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          const SizedBox(height: 1),
          _buildBookingsList(context, user),
        ],
      ),
    );
  }

  Widget _buildSignInPrompt(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.account_circle, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Please sign in to view your bookings'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Add your sign-in navigation logic here
              Navigator.pushNamed(context, '/signin');
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return const Row(
      children: [
        Text(
          'My Schedule',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingsList(BuildContext context, User user) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('payments')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'success')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildErrorState(context, snapshot.error.toString());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildBookingCard(context, data);
          },
        );
      },
    );
  }

  Widget _buildBookingCard(BuildContext context, Map<String, dynamic> data) {
    final trekName = data['trekName'] ?? 'Unknown Trek';
    final location = data['location'] ?? 'Unknown Location';
    final date = _formatDate(data['timestamp'] ?? data['date']);
    final amount = data['amount'] ?? 0;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showBookingDetails(context, data),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.landscape,
                  size: 30,
                  color: Colors.green[700],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trekName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          location,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '₹${amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Chip(
                    label: const Text(
                      'Booked',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    backgroundColor: Colors.green[400],
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Date not specified';
    if (date is Timestamp) {
      return DateFormat('dd MMM yyyy').format(date.toDate());
    }
    if (date is String) {
      return date;
    }
    return 'Date not specified';
  }

 Widget _buildEmptyState(BuildContext context) {
  return const Column(
    children: [
      SizedBox(height: 20),
      Icon(Icons.assignment, size: 150, color: Color.fromARGB(255, 210, 124, 124)),
      SizedBox(height: 16),
      Text(
        'No treks booked yet',
        style: TextStyle(fontSize: 18, color: Color.fromARGB(255, 165, 45, 45)),
      ),
    ],
  );
}


  Widget _buildErrorState(BuildContext context, String error) {
    return Column(
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 48),
        const SizedBox(height: 16),
        const Text(
          'Failed to load bookings',
          style: TextStyle(color: Colors.red),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            // Retry logic
           Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (_) => const _MyScheduleSection()),
);
          },
          child: const Text('Try Again'),
        ),
      ],
    );
  }

  void _showBookingDetails(BuildContext context, Map<String, dynamic> data) {
    final date = _formatDate(data['timestamp'] ?? data['date']);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(data['trekName'] ?? 'Booking Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Location', data['location']),
            _buildDetailRow('Date', date),
            _buildDetailRow('Amount', '₹${data['amount']?.toStringAsFixed(2) ?? '0.00'}'),
            _buildDetailRow('Transaction ID', data['transactionId']),
            _buildDetailRow('Status', 'Confirmed'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value ?? 'N/A')),
        ],
      ),
    );
  }
}