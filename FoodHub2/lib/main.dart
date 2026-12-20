import 'package:flutter/material.dart';
import 'pages/offers_page.dart';
import 'pages/offer_admin_page.dart';
import 'pages/review_page.dart';
import 'pages/invoice_page.dart';
import 'services/launch_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final launchData = await LaunchDataService.getLaunchData();

  runApp(FoodHubApp(launchData: launchData));
}

class FoodHubApp extends StatefulWidget {
  final Map<String, dynamic> launchData;

  const FoodHubApp({
    super.key,
    required this.launchData,
  });

  @override
  State<FoodHubApp> createState() => _FoodHubAppState();
}

class _FoodHubAppState extends State<FoodHubApp>
    with WidgetsBindingObserver {
  late Map<String, dynamic> launchData;

  @override
  void initState() {
    super.initState();
    launchData = widget.launchData;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshLaunchData();
    }
  }

  Future<void> _refreshLaunchData() async {
    final updatedData = await LaunchDataService.getLaunchData();

    if (!mounted) return;

    setState(() {
      launchData = updatedData;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodHub',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: HomePage(launchData: launchData),
    );
  }
}

class HomePage extends StatelessWidget {
  final Map<String, dynamic> launchData;

  const HomePage({
    super.key,
    required this.launchData,
  });

  void openPage(BuildContext context, String title) {
    final Widget page;
    final userRole = launchData['userRole'] as String? ?? 'Not provided';

    if (title == 'Offers') {
      page = const OffersPage();
    } else if (title == 'Manage Offers') {
      page = const AdminOffersPage();
    } else if (title == 'Reviews') {
      page = ReviewPage(
        customerName: launchData['userName'] as String? ?? 'Customer',
        Admin: userRole.trim().toLowerCase() == 'admin');
    } else if (title == 'Invoice') {
      page = InvoicePage(
        ordersJson: launchData['ordersJson'] as String? ?? '[]',
        customerName: launchData['userName'] as String? ?? 'Customer',
      );
    } else {
      page = FeaturePage(title: title);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userRole = launchData['userRole'] as String? ?? 'Not provided';

    final userName = launchData['userName'] as String? ?? 'Customer';

    final Name = userRole.trim().toLowerCase() == 'admin' ? 'Admin' : userName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FoodHub 2'),
        backgroundColor: Color(0xFFD84315),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),

            Text(
              'Welcome, $Name',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),
            FeatureButton(
              title: 'Offers',
              icon: Icons.local_offer,
              onPressed: () => openPage(context, 'Offers'),

            ),

            if (userRole.trim().toLowerCase() == 'admin')
              FeatureButton(
                title: 'Manage Offers',
                icon: Icons.edit,
                onPressed: () => openPage(context, 'Manage Offers'),
              ),

            FeatureButton(
              title: 'Reviews',
              icon: Icons.star,
              onPressed: () => openPage(context, 'Reviews'),
            ),

            if(userRole.trim().toLowerCase() != 'admin')
              FeatureButton(
                title: 'Invoice',
                icon: Icons.receipt_long,
                onPressed: () => openPage(context, 'Invoice'),
              ),
          ],
        ),
      ),
    );
  }
}

class FeatureButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onPressed;

  const FeatureButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Color(0xFFD84315),
          foregroundColor: Colors.white
        ),
      ),
    );
  }
}

class FeaturePage extends StatelessWidget {
  final String title;

  const FeaturePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title page',
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}