import 'dart:async';

import 'package:flutter/material.dart';
import 'package:paa_modul6/models/car_model.dart';
import 'package:paa_modul6/screens/auth/login_screen.dart';
import 'package:paa_modul6/screens/booking/booking_form_screen.dart';
import 'package:paa_modul6/screens/booking/booking_list_screen.dart';
import 'package:paa_modul6/screens/car/car_form_screen.dart';
import 'package:paa_modul6/screens/payment/payment_list_screen.dart';
import 'package:paa_modul6/services/auth_service.dart';
import 'package:paa_modul6/services/car_service.dart';
import 'package:paa_modul6/widgets/car_card.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final _searchController = TextEditingController();
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _role = 'user';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final role = await AuthService.getRole();
    if (mounted) setState(() => _role = role ?? 'user');
    await _fetchCars();
  }

  Future<void> _fetchCars([String? searchQuery]) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await CarService.getCars(search: searchQuery);
      if (!mounted) return;
      setState(() {
        _cars = List<CarModel>.from(result['cars'] as List);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchCars(value.trim());
    });
  }

  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mobil'),
        content: Text('Hapus ${car.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || car.id == null) return;

    try {
      await CarService.deleteCar(car.id!);
      await _fetchCars(_searchController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mobil berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openForm([CarModel? car]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => CarFormScreen(car: car)),
    );
    if (result == true) {
      await _fetchCars(_searchController.text.trim());
    }
  }

  Future<void> _openBookingForm(CarModel car) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => BookingFormScreen(car: car)),
    );
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lihat status booking di menu Booking')),
      );
    }
  }

  Future<void> _openBookingList() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BookingListScreen()),
    );
  }

  Future<void> _openPaymentList() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PaymentListScreen()),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Mobil'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: isAdmin ? 'Konfirmasi Booking' : 'Booking Saya',
            onPressed: _openBookingList,
            icon: const Icon(Icons.list_alt),
          ),
          IconButton(
            tooltip: isAdmin ? 'Verifikasi Pembayaran' : 'Pembayaran Saya',
            onPressed: _openPaymentList,
            icon: const Icon(Icons.payments_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari mobil...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _fetchCars();
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(child: _buildContent(isAdmin)),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _openForm(),
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildContent(bool isAdmin) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Memuat data mobil...');
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _fetchCars(_searchController.text.trim()),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_cars.isEmpty) {
      return const Center(child: Text('Tidak ada data mobil'));
    }

    return RefreshIndicator(
      onRefresh: () => _fetchCars(_searchController.text.trim()),
      child: ListView.builder(
        itemCount: _cars.length,
        itemBuilder: (context, index) {
          final car = _cars[index];
          return CarCard(
            car: car,
            onTap: !isAdmin ? () => _openBookingForm(car) : null,
            onEdit: isAdmin ? () => _openForm(car) : null,
            onDelete: isAdmin ? () => _deleteCar(car) : null,
          );
        },
      ),
    );
  }
}
