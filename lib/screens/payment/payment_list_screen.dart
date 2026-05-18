import 'package:flutter/material.dart';
import 'package:paa_modul6/models/payment_model.dart';
import 'package:paa_modul6/services/auth_service.dart';
import 'package:paa_modul6/services/payment_service.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});

  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  List<PaymentModel> _payments = [];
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
      final payments = await PaymentService.getPayments();
      if (!mounted) return;
      setState(() {
        _role = role ?? 'user';
        _payments = payments;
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

  Future<void> _verify(PaymentModel payment, String status) async {
    if (payment.id == null) return;
    try {
      await PaymentService.verifyPayment(
        id: payment.id!,
        status: status,
        notes: status == 'success'
            ? 'Pembayaran dikonfirmasi admin'
            : 'Pembayaran ditolak admin',
      );
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'success'
                ? 'Pembayaran berhasil diverifikasi'
                : 'Pembayaran ditolak',
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isAdmin ? 'Verifikasi Pembayaran' : 'Pembayaran Saya'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Memuat pembayaran...');
    }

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

    if (_payments.isEmpty) {
      return const Center(child: Text('Belum ada pembayaran'));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _payments.length,
        itemBuilder: (context, index) {
          final payment = _payments[index];
          return _PaymentCard(
            payment: payment,
            isAdmin: _isAdmin,
            onAccept: _isAdmin && payment.status == 'pending'
                ? () => _verify(payment, 'success')
                : null,
            onReject: _isAdmin && payment.status == 'pending'
                ? () => _verify(payment, 'failed')
                : null,
          );
        },
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentModel payment;
  final bool isAdmin;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const _PaymentCard({
    required this.payment,
    required this.isAdmin,
    this.onAccept,
    this.onReject,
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
                    payment.paymentCode ?? 'Pembayaran',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StatusChip(label: payment.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('Booking: ${payment.bookingCode ?? payment.bookingId ?? '-'}'),
            Text(
              'Metode: ${payment.method.replaceAll('_', ' ').toUpperCase()}',
            ),
            if (payment.bankName != null)
              Text('Bank/Provider: ${payment.bankName}'),
            if (payment.accountName != null)
              Text('Atas nama: ${payment.accountName}'),
            if (payment.transactionId != null)
              Text('Transaksi: ${payment.transactionId}'),
            if (isAdmin && payment.userName != null)
              Text('User: ${payment.userName}'),
            const SizedBox(height: 8),
            Text(
              'Rp ${payment.amount.toStringAsFixed(0)}',
              style: const TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (onAccept != null || onReject != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: onAccept,
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Terima'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.block),
                    label: const Text('Tolak'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;

  const _StatusChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'success' => Colors.green,
      'failed' || 'refunded' => Colors.red,
      'pending' => Colors.orange,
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
