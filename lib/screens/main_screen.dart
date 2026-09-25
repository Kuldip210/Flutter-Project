import 'package:flutter/material.dart';
import '../local/pref_helper.dart';
import 'bottom_screens/detection_screen.dart';
import 'bottom_screens/farmer_screen.dart';
import 'bottom_screens/market_price_screen.dart';
import 'bottom_screens/weather_screen.dart';
import 'login_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  Map<String, dynamic>? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await PrefHelper.getUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  void _showProfileDialog() {
    final name = _currentUser?['name'] ?? _currentUser?['username'] ?? 'Farmer';
    final role = _currentUser?['role'] ?? 'farmer';
    final farm = _currentUser?['farm_name'] ?? 'Not specified';
    final phone = _currentUser?['phone_no'] ?? 'Not specified';
    final address = _currentUser?['address'] ?? 'Not specified';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileRow(Icons.badge, "Role", role.toString().toUpperCase()),
            if (farm != 'Not specified')
              _buildProfileRow(Icons.landscape, "Farm", farm.toString()),
            if (phone != 'Not specified')
              _buildProfileRow(Icons.phone, "Phone", phone.toString()),
            if (address != 'Not specified')
              _buildProfileRow(Icons.location_on, "Address", address.toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: () async {
              final nav = Navigator.of(context);
              Navigator.pop(ctx);
              await PrefHelper.logout();
              if (mounted) {
                nav.pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
            icon: const Icon(Icons.logout, size: 18),
            label: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DetectionScreen(),
      FarmerScreen(),
      MarketPricesScreen(),
      WeatherScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agri App'.toUpperCase(),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            if (_currentUser != null)
              Text(
                'Farmer: ${_currentUser?['name'] ?? _currentUser?['username'] ?? 'User'}',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 28),
            tooltip: 'Account & Profile',
            onPressed: _showProfileDialog,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              final nav = Navigator.of(context);
              await PrefHelper.logout();
              if (mounted) {
                nav.pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: "Detection",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note),
            label: "Planning",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: "Mandi",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wb_sunny_outlined),
            label: "Weather",
          ),
        ],
      ),
    );
  }
}
