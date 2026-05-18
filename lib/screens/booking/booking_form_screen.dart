import 'package:flutter/material.dart';
import 'package:paa_modul6/models/car_model.dart';
import 'package:paa_modul6/services/booking_service.dart';
import 'package:paa_modul6/widgets/custom_text_field.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;

  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 2));
  bool _isLoading = false;

  int get _duration =>
      _endDate.difference(_startDate).inDays.clamp(1, 365).toInt();

  double get _estimatedTotal => widget.car.pricePerDay * _duration;

  Future<void> _pickDate({required bool isStart}) async {
    final initialDate = isStart ? _startDate : _endDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;

    setState(() {
      if (isStart) {
        _startDate = date;
        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = date;
        if (!_endDate.isAfter(_startDate)) {
          _startDate = _endDate.subtract(const Duration(days: 1));
        }
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || widget.car.id == null) return;
    setState(() => _isLoading = true);

    try {
      await BookingService.createBooking(
        carId: widget.car.id!,
        startDate: _startDate,
        endDate: _endDate,
        pickupLocation: _pickupController.text.trim(),
        returnLocation: _returnController.text.trim(),
        notes: _notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dibuat'),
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
    _pickupController.dispose();
    _returnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemesanan Mobil'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Membuat booking...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.car.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${widget.car.pricePerDay.toStringAsFixed(0)} / hari',
                  ),
                  const SizedBox(height: 18),
                  _DateTile(
                    label: 'Tanggal Mulai',
                    value: _formatDate(_startDate),
                    onTap: () => _pickDate(isStart: true),
                  ),
                  _DateTile(
                    label: 'Tanggal Selesai',
                    value: _formatDate(_endDate),
                    onTap: () => _pickDate(isStart: false),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    label: 'Lokasi Ambil *',
                    controller: _pickupController,
                    prefixIcon: Icons.place_outlined,
                    validator: _required,
                  ),
                  CustomTextField(
                    label: 'Lokasi Kembali *',
                    controller: _returnController,
                    prefixIcon: Icons.assignment_return_outlined,
                    validator: _required,
                  ),
                  CustomTextField(
                    label: 'Catatan',
                    controller: _notesController,
                    maxLines: 3,
                  ),
                  Card(
                    child: ListTile(
                      title: Text('Estimasi $_duration hari'),
                      trailing: Text(
                        'Rp ${_estimatedTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.event_available),
                    label: const Text('Buat Pemesanan'),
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

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Wajib diisi' : null;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade400),
        ),
        leading: const Icon(Icons.calendar_today_outlined),
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
