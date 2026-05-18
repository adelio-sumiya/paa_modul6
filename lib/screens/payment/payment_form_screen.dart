import 'package:flutter/material.dart';
import 'package:paa_modul6/models/booking_model.dart';
import 'package:paa_modul6/services/payment_service.dart';
import 'package:paa_modul6/widgets/custom_text_field.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class PaymentFormScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentFormScreen({super.key, required this.booking});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _transactionController = TextEditingController();
  final _notesController = TextEditingController();
  String _method = 'transfer_bank';
  bool _isLoading = false;

  final _methods = const [
    'transfer_bank',
    'kartu_kredit',
    'kartu_debit',
    'e_wallet',
    'tunai',
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || widget.booking.id == null) return;
    setState(() => _isLoading = true);

    try {
      await PaymentService.createPayment(
        bookingId: widget.booking.id!,
        method: _method,
        bankName: _bankController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        accountName: _accountNameController.text.trim(),
        transactionId: _transactionController.text.trim(),
        notes: _notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil dikirim'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _bankController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _transactionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Mengirim pembayaran...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: ListTile(
                      title: Text(widget.booking.bookingCode ?? 'Booking'),
                      subtitle: Text(widget.booking.carName),
                      trailing: Text(
                        'Rp ${widget.booking.totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _method,
                    decoration: InputDecoration(
                      labelText: 'Metode Pembayaran',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _methods
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(
                              item.replaceAll('_', ' ').toUpperCase(),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _method = value!),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Nama Bank / Provider',
                    controller: _bankController,
                    prefixIcon: Icons.account_balance_outlined,
                  ),
                  CustomTextField(
                    label: 'Nomor Rekening / Akun',
                    controller: _accountNumberController,
                    prefixIcon: Icons.credit_card_outlined,
                  ),
                  CustomTextField(
                    label: 'Nama Pemilik Akun',
                    controller: _accountNameController,
                    prefixIcon: Icons.person_outline,
                  ),
                  CustomTextField(
                    label: 'ID Transaksi',
                    controller: _transactionController,
                    prefixIcon: Icons.receipt_long_outlined,
                  ),
                  CustomTextField(
                    label: 'Catatan',
                    controller: _notesController,
                    maxLines: 3,
                  ),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.payment),
                    label: const Text('Kirim Pembayaran'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
