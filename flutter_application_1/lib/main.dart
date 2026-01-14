import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import Providers
import 'providers/cart_provider.dart';

// Import Screens
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/history_screen.dart';
import 'screens/inventory_screen.dart';
// TAMBAHKAN IMPORT INI
import 'screens/product_manage_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rfgyalcuaizsjxtuivxu.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJmZ3lhbGN1YWl6c2p4dHVpdnh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcxNjQzNTgsImV4cCI6MjA4Mjc0MDM1OH0.Ugx8TWBIr-i3j7RIbQxycCGD28QX6-hNDNRPWhXdb1A',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Kasir Supabase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6)),
        useMaterial3: true,
      ),
      home: const AuthCheck(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/register': (context) => const RegisterScreen(),
        '/cart': (context) => const CheckoutScreen(),

        // Ubah rute /stok agar membuka ProductManageScreen yang bisa tambah barang
        '/stok': (context) => const ProductManageScreen(), 

        '/history': (context) => HistoryScreen(),

        // Atau jika ingin dipisah rutenya:
        '/inventory': (context) => const InventoryScreen(),
      },
    );
  }
}

class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    return session != null ? const HomeScreen() : const LoginScreen();
  }
}