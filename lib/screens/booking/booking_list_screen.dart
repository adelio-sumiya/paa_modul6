import 'package:flutter/material.dart';
import 'package:paa_modul6/models/booking_model.dart';
import 'package:paa_modul6/screens/payment/payment_form_screen.dart';
import 'package:paa_modul6/services/auth_service.dart';
import 'package:paa_modul6/services/booking_service.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _role = 'user';

  bool get _isAdmin => _role == 'admin';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final role = await AuthService.getRole();
      final bookings = await BookingService.getBookings();
      if (!mounted) return;
      setState(() {
        _role = role ?? 'user';
        _bookings = bookings;
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorMessage = e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmBooking(BookingModel booking) async {
    if (booking.id == null) return;
    try {
      await BookingService.confirmBooking(booking.id!);
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dikonfirmasi'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    if (booking.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Booking'),
        content: Text('Batalkan ${booking.bookingCode ?? booking.carName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await BookingService.cancelBooking(booking.id!);
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dibatalkan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _openPayment(BookingModel booking) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentFormScreen(booking: booking),
      ),
    );
    if (result == true) await _loadData();
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceAll('Exception: ', '')),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isAdmin ? 'Semua Booking' : 'Booking Saya'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const LoadingIndicator(message: 'Memuat booking...');

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_bookings.isEmpty) {
      return const Center(child: Text('Belum ada booking'));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final booking = _bookings[index];
          return _BookingCard(
            booking: booking,
            isAdmin: _isAdmin,
            onPay: booking.paymentStatus == 'unpaid' && !_isAdmin
                ? () => _openPayment(booking)
                : null,
            onConfirm: _isAdmin && booking.status == 'pending'
                ? () => _confirmBooking(booking)
                : null,
            onCancel:
                booking.status == 'pending' || booking.status == 'confirmed'
                ? () => _cancelBooking(booking)
                : null,
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isAdmin;
  final VoidCallback? onPay;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const _BookingCard({
    required this.booking,
    required this.isAdmin,
    this.onPay,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.bookingCode ?? 'Booking',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StatusChip(label: booking.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(booking.carName),
            if (isAdmin && booking.userName != null)
              Text('User: ${booking.userName}'),
            Text('${_format(booking.startDate)} - ${_format(booking.endDate)}'),
            Text('Ambil: ${booking.pickupLocation}'),
            Text('Kembali: ${booking.returnLocation}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rp ${booking.totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StatusChip(label: booking.paymentStatus),
              ],
            ),
            if (onPay != null || onConfirm != null || onCancel != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onPay != null)
                    FilledButton.icon(
                      onPressed: onPay,
                      icon: const Icon(Icons.payment),
                      label: const Text('Bayar'),
                    ),
                  if (onConfirm != null)
                    FilledButton.icon(
                      onPressed: onConfirm,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Konfirmasi'),
                    ),
                  if (onCancel != null)
                    OutlinedButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Batal'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _format(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _StatusChip extends StatelessWidget {
  final String label;

  const _StatusChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'confirmed' || 'success' || 'paid' => Colors.green,
      'cancelled' || 'failed' => Colors.red,
      'pending' || 'unpaid' => Colors.orange,
      _ => Colors.blueGrey,
    };
    return Chip(
      label: Text(label.toUpperCase()),
      visualDensity: VisualDensity.compact,
      backgroundColor: color.shade50,
      labelStyle: TextStyle(color: color.shade700, fontWeight: FontWeight.w600),
    );
  }
}
