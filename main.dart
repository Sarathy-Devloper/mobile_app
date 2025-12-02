import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// ===============================
//           MAIN/APP ENTRY
// ===============================

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // For profile pic and username

  // Check connectivity before running the app
  final connectivityResult = await Connectivity().checkConnectivity();

  if (connectivityResult == ConnectivityResult.none) {
    // If no internet, show error and don't run the app
    runApp(const NoInternetApp({}, key: null));
  } else {
    // If internet is available, run the main app
    runApp(const MyApp());
  }
}

// ===============================
//      NO INTERNET APP
// ===============================
class NoInternetApp extends StatelessWidget {
  const NoInternetApp(Set<dynamic> set, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.signal_wifi_off, size: 64, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                'No Internet Connection',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Please check your internet connection and try again',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  // Check connectivity again
                  final connectivityResult = await Connectivity()
                      .checkConnectivity();
                  if (connectivityResult != ConnectivityResult.none) {
                    // If internet is available, restart the app
                    runApp(const MyApp());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1273EB),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================
//           MY APP
// ===============================

class MyApp extends StatefulWidget {
  static var navigatorKey = GlobalKey<NavigatorState>();

  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) {
    MyAppState? state = context.findAncestorStateOfType<MyAppState>();
    state?.setLocale(newLocale);
  }

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    // Listen for connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      ConnectivityResult result,
    ) {
      setState(() {
        _isOnline = result != ConnectivityResult.none;
      });

      if (!_isOnline) {
        // Show offline message when connection is lost
        _showOfflineSnackbar();
      }
    });
  }

  void _showOfflineSnackbar() {
    ScaffoldMessenger.of(MyApp.navigatorKey.currentContext!).showSnackBar(
      SnackBar(
        content: const Text(
          'No internet connection',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KALSUN INFRA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1273EB),
          primary: const Color(0xFF1273EB),
          secondary: const Color(0xFF1273EB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      locale: _locale,
      home: _isOnline ? const SplashScreen() : const NoConnectionScreen(),
      debugShowCheckedModeBanner: false,
      navigatorKey: MyApp.navigatorKey,
    );
  }
}

// ===============================
//      NO CONNECTION SCREEN
// ===============================

class NoConnectionScreen extends StatelessWidget {
  const NoConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.signal_wifi_off, size: 64, color: Colors.red),
            const SizedBox(height: 20),
            const Text(
              'Connection Lost',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please check your internet connection',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                // Check connectivity again
                final connectivityResult = await Connectivity()
                    .checkConnectivity();
                if (connectivityResult != ConnectivityResult.none) {
                  // If internet is available, navigate to splash screen
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const SplashScreen(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1273EB),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ===============================
//        SPLASH SCREEN
// ===============================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Image.asset('assets/images/Logo.png'),
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================
//           LOGIN PAGE
// ===============================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;
  final _formKey = GlobalKey<FormState>();

  void _login() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );
    }
  }

  void _showRegistrationDialog() {
    showDialog(
      context: context,
      builder: (context) => const RegistrationDialog(),
    );
  }

  Future<void> _signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // User cancelled the sign-in

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Google Sign-In failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Login Page', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1273EB),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Column(
                children: [
                  Text(
                    'KALSUN INFRA',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1273EB),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: const TextStyle(color: Colors.black54),
                  prefixIcon: const Icon(Icons.email, color: Color(0xFF1273EB)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF1273EB)),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(
                    r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: Colors.black54),
                  prefixIcon: const Icon(Icons.lock, color: Color(0xFF1273EB)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: const Color(0xFF1273EB),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF1273EB)),
                  ),
                ),
                obscureText: _obscurePassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1273EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _showRegistrationDialog,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1273EB),
                    side: const BorderSide(color: Color(0xFF1273EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Register ?',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Google Sign-In Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  icon: Image.asset('assets/images/google.png', height: 24),
                  label: const Text('Log In'),
                  onPressed: _signInWithGoogle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Color(0xFF1273EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================
//        DASHBOARD PAGE
// ===============================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final GlobalKey _notificationIconKey = GlobalKey();

  static final List<Widget> _pages = <Widget>[
    HomePage(),
    Center(child: AboutUsPage()),
    Center(child: Text('Sell Page', style: TextStyle(fontSize: 24))),
    MyAdsPage(),
    const AccountPage(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      _showSellOptions(context);
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _showSellOptions(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {
        'name': 'Soils',
        'icon': Icons.terrain,
        'items': [
          'Savudu Soil',
          'Rough Piece Soil',
          'Crusher Soil',
          'Earth Soil',
          'Hill Soil',
          'Dust Powder',
          'M Sand-I',
          'M Sand-II',
        ],
      },
      {
        'name': 'Stones',
        'icon': Icons.landscape,
        'items': ['3/4 inch Stones', '1 1/2 inch Stones'],
      },
      {
        'name': 'Cement',
        'icon': Icons.construction,
        'items': ['Cement Type A', 'Cement Type B'],
      },
      {
        'name': 'Steels',
        'icon': Icons.construction,
        'items': ['8 mm Rods', '10 mm Rods', '12 mm Rods'],
      },
      {
        'name': 'Bricks',
        'icon': Icons.construction,
        'items': ['Red Bricks', 'Concrete Bricks'],
      },
    ];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Category to Sell',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 350, // Adjust height as needed
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: categories.map((category) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(
                                title: Text('Items in ${category['name']}'),
                              ),
                              body: ListView.builder(
                                itemCount: (category['items'] as List).length,
                                itemBuilder: (context, index) {
                                  return ListTile(
                                    title: Text(category['items'][index]),
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Selected ${category['items'][index]}',
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                category['icon'],
                                size: 30,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                category['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotifications() {
    final RenderBox renderBox =
        _notificationIconKey.currentContext!.findRenderObject() as RenderBox;
    final Size size = renderBox.size;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    final List<String> dummyNotifications = [
      'Your order #12345 has been shipped.',
      'You have a new message from support.',
      'Flash Sale! 50% off on all cements.',
      'Welcome to KG! Complete your profile.',
    ];

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height,
        offset.dx + size.width,
        offset.dy + size.height,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 8,
      items: dummyNotifications.map((String message) {
        return PopupMenuItem<String>(
          value: message,
          child: ListTile(
            leading: Icon(
              Icons.notifications_active_outlined,
              color: Theme.of(context).primaryColor,
            ),
            title: Text(message, style: const TextStyle(fontSize: 14)),
          ),
        );
      }).toList(),
    ).then((selectedValue) {
      if (selectedValue == null) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Tapped on: $selectedValue')));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const SizedBox(height: 14),
            Image.asset('assets/images/kg-logo.png'),
          ],
        ),
        backgroundColor: const Color(0xFF1273EB),
        actions: [
          // Cart Icon
          IconButton(
            icon: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartPage()),
              );
            },
            tooltip: 'Cart',
          ),
          // Notifications Icon
          IconButton(
            key: _notificationIconKey,
            icon: const Icon(
              Icons.notifications,
              color: Color.fromARGB(255, 255, 255, 255),
              size: 30,
            ),
            onPressed: _showNotifications,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 255, 255, 255)
                            ..fromRGBO(0, 0, 255, 0.7),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search....',
                        border: InputBorder.none,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.orange,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_filled),
            label: 'Home',
            backgroundColor: const Color.fromARGB(255, 58, 18, 235),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: 'About Us',
            backgroundColor: const Color.fromARGB(255, 58, 18, 235),
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(
                  colors: [
                    Colors.orange,
                    Colors.yellow,
                    Colors.white,
                    Colors.orange,
                  ],
                  stops: [0.0, 0.35, 0.7, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 255, 255, 255)
                      ..fromRGBO(0, 0, 255, 0.7),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1273EB),
                  shape: BoxShape.circle,
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Icon(Icons.add, color: Colors.white, size: 30),
                ),
              ),
            ),
            label: 'Sell',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: 'My Ads',
            backgroundColor: const Color(0xFF1273EB),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: 'Account',
            backgroundColor: const Color(0xFF1273EB),
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromRGBO(33, 150, 243, 1),
        unselectedItemColor: const Color.fromARGB(255, 131, 199, 255),
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

extension on Color {
  fromRGBO(int i, int j, int k, double d) {}
}

// ===============================
//        MY ADS PAGE
// ===============================

class MyAdsPage extends StatefulWidget {
  const MyAdsPage({super.key});

  @override
  State<MyAdsPage> createState() => _MyAdsPageState();
}

class _MyAdsPageState extends State<MyAdsPage> {
  final ImagePicker _picker = ImagePicker();
  final List<AdItem> _ads = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAds();
  }

  Future<void> _loadAds() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _postNewAd() async {
    final XFile? pickedImage = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedImage == null) return;

    final caption = await showDialog<String>(
      context: context,
      builder: (context) => _CaptionDialog(),
    );

    if (caption == null || caption.isEmpty) return;

    setState(() {
      _ads.insert(
        0,
        AdItem(
          imagePath: pickedImage.path,
          caption: caption,
          date: DateTime.now().toIso8601String().split('T')[0],
          price: '₹0', // Default price
        ),
      );
    });
  }

  void _deleteAd(int index) {
    setState(() {
      _ads.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ads'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _postNewAd,
            tooltip: 'Post New Ad',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ads.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _ads.length,
              itemBuilder: (context, index) =>
                  _AdCard(ad: _ads[index], onDelete: () => _deleteAd(index)),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.dynamic_feed_outlined,
            size: 100,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 20),
          const Text(
            'You have no ads yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Post your first ad to showcase your products',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _postNewAd,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Post Your First Ad'),
          ),
        ],
      ),
    );
  }
}

// ===============================
//         AD ITEM CLASS
// ===============================
class AdItem {
  final String imagePath;
  final String caption;
  final String date;
  final String price;

  AdItem({
    required this.imagePath,
    required this.caption,
    required this.date,
    required this.price,
  });
}

// ===============================
//         AD CARD WIDGET
// ===============================
class _AdCard extends StatelessWidget {
  final AdItem ad;
  final VoidCallback onDelete;

  const _AdCard({required this.ad, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: ad.imagePath.startsWith('assets/')
                        ? AssetImage(ad.imagePath) as ImageProvider
                        : FileImage(File(ad.imagePath)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad.caption,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Posted: ${ad.date}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Price: ${ad.price}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===============================
//         CAPTION DIALOG
// ===============================
class _CaptionDialog extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Caption'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Describe your product...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(_controller.text);
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }
}

// ===============================
//        ACCOUNT PAGE
// ===============================

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  File? _image;
  String userName = 'Username'; // Default user name

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
    }
  }

  void _showEditNameDialog() {
    TextEditingController nameController = TextEditingController(
      text: userName,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'New User Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                userName = nameController.text;
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        const SizedBox(height: 30),
        Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey,
                  backgroundImage: _image != null ? FileImage(_image!) : null,
                  child: _image == null
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(
                        Icons.cloud_upload,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _showEditNameDialog,
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.edit, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            const Text(
              'View and edit profile',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Divider(),
        _buildMenuOption(
          context,
          icon: Icons.favorite_outline,
          title: 'Wishlist',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WishlistPage()),
            );
          },
        ),
        _buildMenuOption(
          context,
          icon: Icons.settings_outlined,
          title: 'Settings',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsPage()),
            );
          },
        ),
        _buildMenuOption(
          context,
          icon: Icons.feedback_outlined,
          title: 'Feedback & Rating',
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => const FeedbackDialog(),
            );
          },
        ),
        _buildMenuOption(
          context,
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy Policy',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PrivacyPolicyPage(),
              ),
            );
          },
        ),
        _buildMenuOption(
          context,
          icon: Icons.language,
          title: 'Select Language',
          onTap: () {
            _showLanguageSelectionDialog();
          },
        ),
      ],
    );
  }

  ListTile _buildMenuOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const Center(child: Text('Privacy Policy Content')),
    );
  }

  const PrivacyPolicyPage({super.key});
}

// ===============================
//         WISHLIST PAGE
// ===============================

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});
  
  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlistItems();
  }

  Future<void> _loadWishlistItems() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList('wishlist_items');

    if (jsonList != null) {
      setState(() {
        _wishlistItems = jsonList
            .map((item) => WishlistItem.fromJson(json.decode(item)))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _removeItem(int index) async {
    setState(() {
      _wishlistItems.removeAt(index);
    });
    await _saveWishlistItems();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Removed from Wishlist')));
  }

  Future<void> _clearWishlist() async {
    setState(() {
      _wishlistItems.clear();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('wishlist_items');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Wishlist cleared')));
  }

  Future<void> _saveWishlistItems() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = _wishlistItems.map((item) => json.encode(item.toJson())).toList();
    await prefs.setStringList('wishlist_items', jsonList);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
        actions: [
          if (_wishlistItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: _clearWishlist,
              tooltip: 'Clear All',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _wishlistItems.isEmpty
          ? _buildEmptyState()
          : _buildWishlistContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Your Wishlist is Empty',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add items you want to save for later',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const DashboardPage()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.explore),
            label: const Text('Explore'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistContent() {
    return ListView.builder(
      itemCount: _wishlistItems.length,
      itemBuilder: (context, index) {
        final item = _wishlistItems[index];
        return Dismissible(
          key: ValueKey(item.title),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          direction: DismissDirection.endToStart,
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Confirm'),
                content: const Text('Remove this item from Wishlist?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) => _removeItem(index),
          child: Card(
            elevation: 1,
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      item.imagePath,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.price,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red,
                    onPressed: () => _removeItem(index),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ===============================
//         WISHLIST ITEM CLASS
// ===============================
class WishlistItem {
  final String title;
  final String category;
  final String price;
  final String imagePath;

  WishlistItem({
    required this.title,
    required this.category,
    required this.price,
    required this.imagePath,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      title: json['title'],
      category: json['category'],
      price: json['price'],
      imagePath: json['imagePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'price': price,
      'imagePath': imagePath,
    };
  }
}

// ===============================
//         SETTINGS PAGE
// ===============================

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // Change Password Dialog
  void _showChangePasswordDialog(BuildContext context) {
    final TextEditingController passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: TextField(
          controller: passwordController,
          decoration: const InputDecoration(
            labelText: 'New Password',
            border: OutlineInputBorder(),
          ),
          obscureText: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPassword = passwordController.text;
              if (newPassword.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password must be at least 6 characters'),
                  ),
                );
                return;
              }
              try {
                await FirebaseAuth.instance.currentUser?.updatePassword(
                  newPassword,
                );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password changed successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  // Delete Account Dialog
  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await FirebaseAuth.instance.currentUser?.delete();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account deleted successfully')),
                );
                // Optional: Navigate to login page after account deletion
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Logout Function
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            onTap: () => _showChangePasswordDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text(
              'Delete Account',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _showDeleteAccountDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout_outlined),
            title: const Text('Logout'),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}

// ===============================
//         REGISTRATION DIALOG
// ===============================
class RegistrationDialog extends StatefulWidget {
  const RegistrationDialog({super.key});

  @override
  State<RegistrationDialog> createState() => _RegistrationDialogState();
}

class _RegistrationDialogState extends State<RegistrationDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;

  late AnimationController _dialogController;
  late Animation<double> _dialogScale;

  @override
  void initState() {
    super.initState();
    _dialogController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _dialogScale = CurvedAnimation(
      parent: _dialogController,
      curve: Curves.elasticOut,
    );
    _dialogController.forward();
  }

  @override
  void dispose() {
    _dialogController.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Registration successful!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _dialogScale,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Register',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1273EB),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: fullNameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    if (value.length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: const Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value)) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: const Color(0xFF1273EB),
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    if (!RegExp(
                      r'^(?=.*[A-Za-z])(?=.*\d).{6,}$',
                    ).hasMatch(value)) {
                      return 'Password must contain letters and numbers';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1273EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===============================
//         ABOUT US PAGE
// ===============================
class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  final List<Map<String, String>> aboutCards = const [
    {
      'title': 'Complete Site Preparation',
      'desc': 'From land survey to compound wall, we handle it all.',
      'imagePath': 'assets/images/site-prepration.png',
    },
    {
      'title': 'Professional & Prompt Execution',
      'desc': 'We value your timelines and investments.',
      'imagePath': 'assets/images/prof_prompt.png',
    },
    {
      'title': 'Approval & Compliance Support',
      'desc': 'We take care of paperwork and approvals for you.',
      'imagePath': 'assets/images/approval_complaince.png',
    },
    {
      'title': 'Expert Team & Quality Workmanship',
      'desc':
          'Our team ensures your land is ready for hassle-free construction..',
      'imagePath': 'assets/images/expert_team.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Why choose us?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1273EB),
          ),
        ),
        const SizedBox(height: 24),
        Column(
          children: aboutCards.map((card) {
            return Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: Image.asset(
                      card['imagePath']!,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Text(
                          card['title']!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1273EB),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          card['desc']!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ===============================
//         FEEDBACK DIALOG
// ===============================
class FeedbackDialog extends StatefulWidget {
  const FeedbackDialog({super.key});

  @override
  State<FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<FeedbackDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  double _rating = 0;

  void _submitFeedback() {
    if (_formKey.currentState!.validate() && _rating > 0) {
      Navigator.of(context).pop();
      // Show a popup indicating successful rating
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Rated successfully!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please provide a rating')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Feedback & Rating'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a subject'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _feedbackController,
                decoration: const InputDecoration(
                  labelText: 'Your Words',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter your feedback'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Rating:'),
                  const SizedBox(width: 0),
                  for (int i = 1; i <= 4; i++)
                    IconButton(
                      icon: Icon(
                        i <= _rating ? Icons.star : Icons.star_border,
                        color: const Color.fromARGB(255, 34, 143, 43),
                      ),
                      onPressed: () {
                        setState(() {
                          _rating = i.toDouble();
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submitFeedback, child: const Text('Submit')),
      ],
    );
  }
}

// ===============================
//         CART PAGE
// ===============================
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _cartItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  Future<void> _loadCartItems() async {
    final cart = await getCart();
    setState(() {
      _cartItems = cart;
      _isLoading = false;
    });
  }

  Future<void> _removeCartItem(int index) async {
    setState(() {
      _cartItems.removeAt(index);
    });
    await setCart(_cartItems); // Save updated cart to SharedPreferences
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Item removed from cart')));
  }

  @override
  Widget build(BuildContext context) {
    double totalAmount = _cartItems.fold(0, (sum, item) {
      // Remove currency symbol and commas for calculation
      String price = item.price.replaceAll(RegExp(r'[₹,]'), '');
      double value = double.tryParse(price) ?? 0;
      return sum + value;
    });

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.close, color: Colors.red, size: 48),
                  SizedBox(height: 8),
                  Text('Your cart is empty', style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return ListTile(
                        title: Text(item.title),
                        subtitle: Text(item.price),
                        leading: Image.asset(
                          item.imagePath,
                          width: 50,
                          height: 50,
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await _removeCartItem(index);
                          },
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) =>
                                  CheckoutFormDialog(totalAmount: totalAmount),
                            );
                          },
                          child: const Text('Checkout Payment'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ===============================
//         CART ITEM CLASS
// ===============================
class CartItem {
  final String title;
  final String price;
  final String imagePath;

  CartItem({required this.title, required this.price, required this.imagePath});

  Map<String, dynamic> toJson() {
    return {'title': title, 'price': price, 'imagePath': imagePath};
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      title: json['title'],
      price: json['price'],
      imagePath: json['imagePath'],
    );
  }
}

// ===============================
//         ADD TO CART FUNCTION
// ===============================
Future<void> addToCart(CartItem item) async {
  final cart = await getCart();
  cart.add(item);
  await setCart(cart);
}

Future<void> setCart(List<CartItem> cart) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
    'cart',
    cart.map((item) => json.encode(item.toJson())).toList(),
  );
}

Future<List<CartItem>> getCart() async {
  final prefs = await SharedPreferences.getInstance();
  final List<String>? jsonList = prefs.getStringList('cart');
  return jsonList
          ?.map((json) => CartItem.fromJson(jsonDecode(json)))
          .toList() ??
      [];
}

// ===============================
//         HOME PAGE
// ===============================
class HomePage extends StatelessWidget {
  HomePage({super.key});

  final List<Map<String, String>> imgList = [
    {'image': 'assets/images/Soil-test.jpg', 'title': 'Soil Testing'},
    {
      'image': 'assets/images/Topo-sketch.jpg',
      'title': 'Land Survey with Topo Sketch',
    },
    {'image': 'assets/images/cleaning-soil.jpg', 'title': 'Site Cleaning'},
    {
      'image': 'assets/images/architect-drawing.jpg',
      'title': ' Architect Drawing',
    },
    {
      'image': 'assets/images/soil-Filling.jpg',
      'title': ' Soil Filling & Levelling',
    },
  ];

  final List<Map<String, String>> categories = [
    {
      'name': 'Soils',
      'image': 'assets/images/soil-Filling.jpg',
      'price': '₹2000',
    },
    {'name': 'Stones', 'image': 'assets/images/jalli-2.png', 'price': '₹3000'},
    {
      'name': 'Bricks',
      'image': 'assets/images/red-bricks.png',
      'price': '₹2500',
    },
    {
      'name': 'Steels',
      'image': 'assets/images/iron-rod3.png',
      'price': '₹5000',
    },
    {'name': 'Cement', 'image': 'assets/images/cemen2.png', 'price': '₹400'},
  ];

  final Map<String, List<Map<String, String>>> categoryItems = {
    'Soils': [
      {
        'name': 'Savudu Soil',
        'price': '₹2000',
        'image': 'assets/images/soil.png',
      },
      {'name': 'Rough Piece Soil', 'price': '₹1800'},
      {'name': 'Crusher Soil', 'price': '₹2200'},
      {'name': 'Earth Soil', 'price': '₹2100'},
      {'name': 'Hill Soil', 'price': '₹2500'},
      {'name': 'Dust Powder', 'price': '₹2300'},
      {'name': 'M Sand-I', 'price': '₹2000'},
      {'name': 'M Sand-II', 'price': '₹1900'},
    ],
    'Stones': [
      {'name': '3/4 inch Stones', 'price': '₹3200'},
      {'name': '1 1/2 inch Stones', 'price': '₹3500'},
    ],
    'Bricks': [
      {'name': 'Red Bricks', 'price': '₹2500'},
      {'name': 'Concrete Bricks', 'price': '₹2700'},
    ],
    'Steels': [
      {'name': '8 mm Rods', 'price': '₹5000'},
      {'name': '10 mm Rods', 'price': '₹5200'},
      {'name': '12 mm Rods', 'price': '₹5400'},
    ],
    'Cement': [
      {'name': 'Cement Type A', 'price': '₹400'},
      {'name': 'Cement Type B', 'price': '₹420'},
    ],
  };

  // void _addToCart(BuildContext context, Map<String, String> category) async {
  //   final item = CartItem(
  //     title: category['name']!,
  //     price: category['price']!,
  //     imagePath: category['image']!,
  //   );
  //   await addToCart(item);
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(content: Text('${category['name']} added to cart!')),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color.fromARGB(255, 255, 255, 255),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Our Services',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1273EB),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Carousel Slider
        CarouselSlider(
          options: CarouselOptions(
            height: 180.0,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            enlargeCenterPage: true,
            viewportFraction: 0.85,
          ),
          items: imgList.map((item) {
            return Builder(
              builder: (BuildContext context) {
                return Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          item['image']!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['title']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                );
              },
            );
          }).toList(),
        ),
        // --- Category Grid ---
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Categories',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1273EB),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // two per row
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.96,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                onTap: () {
                  String categoryName = category['name']!;
                  showDialog(
                    context: context,
                    builder: (context) => CategoryItemsDialog(
                      categoryName: categoryName,
                      items: categoryItems[categoryName] ?? [],
                      imagePath: category['image']!,
                    ),
                  );
                },
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            category['image']!,
                            height: 80,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        // Text(
                        //   category['price']!,
                        //   style: const TextStyle(
                        //     color: Colors.green,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                        // IconButton(
                        //   icon: const Icon(
                        //     Icons.add_shopping_cart,
                        //     color: Colors.blue,
                        //   ),
                        //   onPressed: () => _addToCart(context, category),
                        // ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ===============================
//         CHECKOUT PAGE
// ===============================

class CheckoutPage extends StatelessWidget {
  final double totalAmount;
  const CheckoutPage({super.key, required this.totalAmount});

  @override
  Widget build(BuildContext context) {
    // Example static UPI string for QR code (replace with your actual UPI details)
    String upiString =
        "upi://pay?pa=sarudavid4422-1@okaxis&pn=KalsunInfra&am=${totalAmount.toStringAsFixed(2)}&cu=INR";

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // BHIM UPI Icon
            Image.asset('assets/images/bhim.png', height: 150, width: 400),
            const SizedBox(height: 24),
            // QR Code
            QrImageView(data: upiString, size: 240.0),
            const SizedBox(height: 24),
            Text(
              'Scan this QR with any UPI app',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Total: ₹${totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===============================
//         CATEGORY ITEMS DIALOG
// ===============================

class CategoryItemsDialog extends StatelessWidget {
  final String categoryName;
  final List<Map<String, String>> items;
  final String imagePath;

  const CategoryItemsDialog({
    required this.categoryName,
    required this.items,
    required this.imagePath,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Image.asset(imagePath, height: 32, width: 32),
          const SizedBox(width: 8),
          Text(categoryName),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              title: Text(item['name']!),
              subtitle: Text(item['price']!),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.add_shopping_cart, color: Colors.blue),
                    onPressed: () async {
                      // Call your addToCart function here
                      final cartItem = CartItem(
                        title: item['name']!,
                        price: item['price']!,
                        imagePath: imagePath,
                      );
                      await addToCart(cartItem);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item['name']} added to cart!'),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.favorite_outline, color: Colors.red),
                    onPressed: () async {
                      // Call your addToWishlist function here
                      final wishlistItem = WishlistItem(
                        title: item['name']!,
                        category: categoryName,
                        price: item['price']!,
                        imagePath: imagePath,
                      );
                      await addToWishlist(wishlistItem);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item['name']} added to wishlist!'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

Future<void> addToWishlist(WishlistItem item) async {
  final wishlist = await getWishlist();
  wishlist.add(item);
  await setWishlist(wishlist);
}

Future<List<WishlistItem>> getWishlist() async {
  final prefs = await SharedPreferences.getInstance();
  final List<String>? jsonList = prefs.getStringList('wishlist_items');
  return jsonList
          ?.map((json) => WishlistItem.fromJson(jsonDecode(json)))
          .toList() ??
      [];
}

Future<void> setWishlist(List<WishlistItem> wishlist) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
    'wishlist_items',
    wishlist.map((item) => json.encode(item.toJson())).toList(),
  );
}

void _showLanguageSelectionDialog() {
  var context = MyApp.navigatorKey.currentContext;
  showDialog(
    context: context!,
    builder: (context) {
      // Ensure that MyAppState is not null
      final MyAppState? appState = context
          .findAncestorStateOfType<MyAppState>();
      if (appState == null) {
        // Handle the case where appState is null
        return AlertDialog(
          title: const Text('Error'),
          content: const Text('Unable to access language settings.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      }

      return AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('English'),
              onTap: () {
                appState.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('தமிழ் (Tamil)'),
              onTap: () {
                appState.setLocale(const Locale('ta'));
                Navigator.pop(context);
              },
            ),
            // Add more languages as needed
          ],
        ),
      );
    },
  );
}

class AppLocalizations {
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'login': 'Login',
      'welcome': 'Welcome',
      'email': 'Email',
      'phone': 'Phone Number',
      'password': 'Password',
      'forgot_password': 'Forgot Password?',
      'submit': 'Submit',
      'about_us': 'About Us',
      'feedback': 'Feedback & Rating',
      'cart': 'My Cart',
      'checkout': 'Checkout',
      'total': 'Total',
      'language_selection': 'Language Selection',
      'select_language': 'Select Language',
      'english': 'English',
      'tamil': 'Tamil',
      'kalsun_infra': 'Kalsun Infra',
      'complete_site_preparation': 'Complete Site Preparation',
      'professional_prompt_execution': 'Professional & Prompt Execution',
      'approval_compliance_support': 'Approval & Compliance Support',
      'expert_team_quality_workmanship': 'Expert Team & Quality Workmanship',
      'workmanship': 'Workmanship',
      'site_survey': 'Site Survey',
      'land_survey': 'Land Survey',
      'soil_testing': 'Soil Testing',
      'site_cleaning': 'Site Cleaning',
      'architect_drawing': 'Architect Drawing',
      'soil_filling_levelling': 'Soil Filling & Levelling',
      'savudu_soil': 'Savudu Soil',
      'rough_piece_soil': 'Rough Piece Soil',
      'crusher_soil': 'Crusher Soil',
      'earth_soil': 'Earth Soil',
      'hill_soil': 'Hill Soil',
      'dust_powder': 'Dust Powder',
      'm_sand_i': 'M Sand-I',
      'm_sand_ii': 'M Sand-II',
      'three_four_inch_stones': '3/4 inch Stones',
      'one_half_inch_stones': '1 1/2 inch Stones',
      'two_inch_stones': '2 inch Stones',
      'three_inch_stones': '3 inch Stones',
      'red_bricks': 'Red Bricks',
      'grey_bricks': 'Grey Bricks',
      'concrete_bricks': 'Concrete Bricks',
      'eight_mm_rods': '8 mm Rods',
      'ten_mm_rods': '10 mm Rods',
      'twelve_mm_rods': '12 mm Rods',
      'cement_type_a': 'Cement Type A',
      'cement_type_b': 'Cement Type B',
      'add_to_cart': 'Add to Cart',
      'add_to_wishlist': 'Add to Wishlist',
      'item_added_to_cart': 'Item added to cart',
      'item_added_to_wishlist': 'Item added to wishlist',
      'scan_qr_with_upi_app': 'Scan QR with UPI app',
      'total_amount': 'Total Amount',
      'success': 'Success',
      'rated_successfully': 'Rated successfully!',
      'error': 'Error',
      'item_not_found': 'Item not found',
      'no_items_in_cart': 'No items in cart',
      'no_items_in_wishlist': 'No items in wishlist',
      'payment_successful': 'Payment Successful',
      'payment_failed': 'Payment Failed',
      'payment_pending': 'Payment Pending',
      'payment_canceled': 'Payment Canceled',
      'payment_initiated': 'Payment Initiated',
      'payment_processing': 'Payment Processing',
      'payment_completed': 'Payment Completed',
      'payment_refunded': 'Payment Refunded',
      'payment_error': 'Payment Error',
      'payment_method': 'Payment Method',
      'upi_payment': 'UPI Payment',
      'card_payment': 'Card Payment',
      'net_banking': 'Net Banking',
      'wallet_payment': 'Wallet Payment',
      'cash_on_delivery': 'Cash on Delivery',
      'select_payment_method': 'Select Payment Method',
      'payment_details': 'Payment Details',
      'order_summary': 'Order Summary',
      'order_id': 'Order ID',
      'order_date': 'Order Date',
      'order_status': 'Order Status',
      'order_total': 'Order Total',
      'order_items': 'Order Items',
      'order_details': 'Order Details',
      'order_history': 'Order History',
      'no_orders_found': 'No orders found',

      // Add all English strings here
    },
    'ta': {
      'login': 'உள்நுழையவும்',
      'welcome': 'வரவேற்கிறோம்',
      'email': 'மின்னஞ்சல்',
      'phone': 'தொலைபேசி எண்',
      'password': 'கடவுச்சொல்',
      'forgot_password': 'கடவுச்சொல் மறந்துவிட்டீர்களா?',
      'submit': 'சமர்ப்பிக்கவும்',
      'about_us': 'எங்களைப் பற்றி',
      'feedback': 'கருத்து & மதிப்பீடு',
      'cart': 'என் கார்ட்',
      'checkout': 'செலுத்துதல்',
      'total': 'மொத்தம்',
      'language_selection': 'மொழி தேர்வு',
      'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
      'english': 'English',
      'tamil': 'தமிழ்',
      'kalsun_infra': 'கல்சன் இன்ஃப்ரா',
      'complete_site_preparation': 'முழுமையான தளத் தயாரிப்பு',
      'professional_prompt_execution': 'தொழில்முறை மற்றும் விரைவான செயல்பாடு',
      'approval_compliance_support': 'அங்கீகாரம் மற்றும் ஒத்துழைப்பு ஆதரவு',
      'expert_team_quality_workmanship': 'நிபுணத்துவ குழு மற்றும் தரமான',
      'workmanship': 'வேலைத்திறன்',
      'site_survey': 'தள ஆய்வு',
      'land_survey': 'நில ஆய்வு',
      'soil_testing': 'மண் சோதனை',
      'site_cleaning': 'தள சுத்தம்',
      'architect_drawing': 'விளக்கப்படம் வரைபடம்',
      'soil_filling_levelling': 'மண் நிரப்புதல் மற்றும் சமமாக்குதல்',
      'savudu_soil': 'சவுது மண்',
      'rough_piece_soil': 'கடின துண்டு மண்',
      'crusher_soil': 'கிரஷர் மண்',
      'earth_soil': 'பூமி மண்',
      'hill_soil': 'மலை மண்',
      'dust_powder': 'தூசி தூள்',
      'm_sand_i': 'M Sand-I',
      'm_sand_ii': 'M Sand-II',
      'three_four_inch_stones': '3/4 அங்குல கற்கள்',
      'one_half_inch_stones': '1 1/2 அங்குல கற்கள்',
      'red_bricks': 'சிவப்பு கற்கள்',
      'concrete_bricks': 'கான்கிரீட் கற்கள்',
      'eight_mm_rods': '8 mm ராட்கள்',
      'ten_mm_rods': '10 mm ராட்கள்',
      'twelve_mm_rods': '12 mm ராட்கள்',
      'cement_type_a': 'சிமெண்ட் வகை A',
      'cement_type_b': 'சிமெண்ட் வகை B',
      'add_to_cart': 'கார்ட்டில் சேர்க்கவும்',
      'add_to_wishlist': 'விருப்பப்பட்டியலில் சேர்க்கவும்',
      'item_added_to_cart': 'பொருள் கார்ட்டில் சேர்க்கப்பட்டது',
      'item_added_to_wishlist': 'பொருள் விருப்பப்பட்டியலில் சேர்க்கப்பட்டது',
      'scan_qr_with_upi_app': 'UPI செயலியில் QR ஐ ஸ்கேன் செய்யவும்',
      'total_amount': 'மொத்த தொகை',
      'success': 'வெற்றி',
      'rated_successfully': 'மதிப்பீடு வெற்றிகரமாக!',
      'error': 'பிழை',
      'item_not_found': 'பொருள் காணப்படவில்லை',
      'no_items_in_cart': 'கார்ட்டில் பொருட்கள் இல்லை',
      'no_items_in_wishlist': 'விருப்பப்பட்டியலில் பொருட்கள் இல்லை',
      'no_items_in_order': 'பதினோட்டில் பொருட்கள் இல்லை',
      'payment_successful': 'செலுத்துதல் வெற்றிகரமாக',
      'payment_failed': 'செலுத்துதல் தோல்வியடைந்தது',
      'payment_pending': 'செலுத்துதல் நிலுவையில் உள்ளது',
      'payment_canceled': 'செலுத்துதல் ரத்து செய்யப்பட்டது',
      'payment_initiated': 'செலுத்துதல் தொடங்கப்பட்டது',
      'payment_processing': 'செலுத்துதல் செயலாக்கத்தில் உள்ளது',
      'payment_completed': 'செலுத்துதல் முடிந்தது',
      'payment_refunded': 'செலுத்துதல் திரும்பப்பெற்றது',
      'payment_error': 'செலுத்துதல் பிழை',
      'payment_method': 'செலுத்தும் முறை',
      'upi_payment': 'UPI செலுத்துதல்',
      'card_payment': 'கார்டு செலுத்துதல்',
      'net_banking': 'நெட் பேங்கிங்',
      'wallet_payment': 'வாலட் செலுத்துதல்',
      'cash_on_delivery': 'டெலிவரி நேரத்தில் பணம் செலுத்துதல்',
      'select_payment_method': 'செலுத்தும் முறையைத் தேர்ந்தெடுக்கவும்',
      'payment_details': 'செலுத்தும் விவரங்கள்',
      'order_summary': 'பதிவு சுருக்கம்',
      'order_id': 'பதிவு ஐடி',
      'order_date': 'பதிவு தேதி',
      'order_status': 'பதிவு நிலை',
      'order_total': 'பதிவு மொத்தம்',
      'order_items': 'பதிவு பொருட்கள்',
      'order_details': 'பதிவு விவரங்கள்',
      'order_history': 'பதிவு வரலாறு',
      'no_orders_found': 'பதிவுகள் காணப்படவில்லை',
      // Add all Tamil strings here
    },
  };

  static String getTranslatedValue(BuildContext context, String key) {
    final Locale locale = Localizations.localeOf(context);
    return _localizedValues[locale.languageCode]![key] ?? key;
  }
}

class CheckoutFormDialog extends StatefulWidget {
  final double totalAmount;

  const CheckoutFormDialog({super.key, required this.totalAmount});

  @override
  _CheckoutFormDialogState createState() => _CheckoutFormDialogState();
}

class _CheckoutFormDialogState extends State<CheckoutFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final TextEditingController _otpController = TextEditingController();

  bool _isEmailVerified = false;
  bool _otpSent = false;
  String _generatedOtp = '';

  // Simulate sending OTP to email
  void _sendOtp() {
    final email = _emailController.text.trim();
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email before verifying')),
      );
      return;
    }

    // Generate 6-digit OTP
    _generatedOtp = (100000 + (999999 - 100000) * (new DateTime.now().millisecondsSinceEpoch % 1000) / 1000).toInt().toString().padLeft(6, '0');

    // For demo, just show the OTP in a snackbar (replace with actual email sending)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('OTP sent to $email: $_generatedOtp')),
    );

    setState(() {
      _otpSent = true;
      _isEmailVerified = false;
      _otpController.clear();
    });
  }

  void _verifyOtp() {
    if (_otpController.text.trim() == _generatedOtp) {
      setState(() {
        _isEmailVerified = true;
        _otpSent = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email verified successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP, please try again')),
      );
    }
  }

  void _submitForm() {
    if (!_isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please verify your email before submitting')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      // Navigate to the QR code page with the total amount
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => CheckoutPage(totalAmount: widget.totalAmount),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Checkout Details'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email Address'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email address';
                        } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                      enabled: !_isEmailVerified,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isEmailVerified ? null : _sendOtp,
                    child: Text(_isEmailVerified ? 'Verified' : 'Verify'),
                  ),
                ],
              ),
              if (_otpSent)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _otpController,
                          decoration: const InputDecoration(
                            labelText: 'Enter OTP',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _verifyOtp,
                        child: const Text('Submit OTP'),
                      ),
                    ],
                  ),
                ),
              TextFormField(
                controller: _mobileController,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your mobile number';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Current Location',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your current location';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _pincodeController,
                decoration: const InputDecoration(labelText: 'Pincode'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your pincode';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your address';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submitForm, child: const Text('Submit')),
      ],
    );
  }
}