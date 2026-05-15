import 'package:flutter/material.dart';
import 'package:paa_modul6/models/car_model.dart';
import 'package:paa_modul6/services/car_service.dart';
import 'package:paa_modul6/widgets/custom_text_field.dart';
import 'package:paa_modul6/widgets/loading_indicator.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car;

  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _licensePlateController;
  late final TextEditingController _colorController;
  late final TextEditingController _priceController;
  late final TextEditingController _seatsController;
  late final TextEditingController _mileageController;
  late final TextEditingController _locationController;
  late final TextEditingController _descController;

  String _selectedType = 'sedan';
  String _selectedTransmission = 'manual';
  String _selectedFuel = 'bensin';
  bool _isAvailable = true;
  bool _isLoading = false;

  final List<String> _types = [
    'sedan',
    'suv',
    'mpv',
    'hatchback',
    'pickup',
    'van',
  ];
  final List<String> _transmissions = ['manual', 'automatic'];
  final List<String> _fuels = ['bensin', 'diesel', 'hybrid', 'electric'];

  @override
  void initState() {
    super.initState();
    final car = widget.car;

    _nameController = TextEditingController(text: car?.name ?? '');
    _brandController = TextEditingController(text: car?.brand ?? '');
    _modelController = TextEditingController(text: car?.model ?? '');
    _yearController = TextEditingController(text: car?.year.toString() ?? '');
    _licensePlateController = TextEditingController(
      text: car?.licensePlate ?? '',
    );
    _colorController = TextEditingController(text: car?.color ?? '');
    _priceController = TextEditingController(
      text: car?.pricePerDay.toStringAsFixed(0) ?? '',
    );
    _seatsController = TextEditingController(text: car?.seats.toString() ?? '');
    _mileageController = TextEditingController(
      text: car?.mileage?.toStringAsFixed(0) ?? '',
    );
    _locationController = TextEditingController(text: car?.location ?? '');
    _descController = TextEditingController(text: car?.description ?? '');

    if (car != null) {
      if (_types.contains(car.type)) _selectedType = car.type;
      if (_transmissions.contains(car.transmission)) {
        _selectedTransmission = car.transmission;
      }
      if (_fuels.contains(car.fuel)) _selectedFuel = car.fuel;
      _isAvailable = car.isAvailable;
    }
  }

  Future<void> _saveCar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final carData = CarModel(
        id: widget.car?.id,
        name: _nameController.text.trim(),
        brand: _brandController.text.trim(),
        model: _nullIfBlank(_modelController.text),
        type: _selectedType,
        year: int.parse(_yearController.text.trim()),
        licensePlate: _licensePlateController.text.trim(),
        color: _nullIfBlank(_colorController.text),
        pricePerDay: double.parse(_priceController.text.trim()),
        seats: int.parse(_seatsController.text.trim()),
        transmission: _selectedTransmission,
        fuel: _selectedFuel,
        mileage: _mileageController.text.trim().isEmpty
            ? null
            : double.parse(_mileageController.text.trim()),
        location: _nullIfBlank(_locationController.text),
        description: _nullIfBlank(_descController.text),
        isAvailable: _isAvailable,
        images: widget.car?.images ?? [],
        features: widget.car?.features ?? [],
      );

      if (widget.car == null) {
        await CarService.createCar(carData);
      } else {
        await CarService.updateCar(widget.car!.id!, carData);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.car == null
                ? 'Mobil berhasil ditambahkan'
                : 'Mobil berhasil diperbarui',
          ),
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

  String? _nullIfBlank(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _mileageController.dispose();
    _locationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.car == null ? 'Tambah Mobil' : 'Edit Mobil'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Menyimpan data...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  CustomTextField(
                    label: 'Nama Mobil *',
                    controller: _nameController,
                    validator: _required,
                  ),
                  CustomTextField(
                    label: 'Merek *',
                    controller: _brandController,
                    validator: _required,
                  ),
                  CustomTextField(label: 'Model', controller: _modelController),
                  CustomTextField(
                    label: 'Tahun *',
                    controller: _yearController,
                    keyboardType: TextInputType.number,
                    validator: _intValidator,
                  ),
                  CustomTextField(
                    label: 'Plat Nomor *',
                    controller: _licensePlateController,
                    validator: _required,
                  ),
                  CustomTextField(
                    label: 'Harga/Hari (Rp) *',
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    validator: _doubleValidator,
                  ),
                  CustomTextField(
                    label: 'Kursi *',
                    controller: _seatsController,
                    keyboardType: TextInputType.number,
                    validator: _intValidator,
                  ),
                  CustomTextField(
                    label: 'Jarak Tempuh',
                    controller: _mileageController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      return double.tryParse(value.trim()) == null
                          ? 'Harus angka'
                          : null;
                    },
                  ),
                  CustomTextField(label: 'Warna', controller: _colorController),
                  _buildDropdown('Tipe', _types, _selectedType, (value) {
                    setState(() => _selectedType = value!);
                  }),
                  _buildDropdown(
                    'Transmisi',
                    _transmissions,
                    _selectedTransmission,
                    (value) => setState(() => _selectedTransmission = value!),
                  ),
                  _buildDropdown('Bahan Bakar', _fuels, _selectedFuel, (value) {
                    setState(() => _selectedFuel = value!);
                  }),
                  SwitchListTile(
                    title: const Text('Ketersediaan'),
                    subtitle: Text(
                      _isAvailable
                          ? 'Mobil tersedia disewa'
                          : 'Mobil sedang tidak tersedia',
                    ),
                    value: _isAvailable,
                    activeThumbColor: Colors.green,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (value) {
                      setState(() => _isAvailable = value);
                    },
                  ),
                  CustomTextField(
                    label: 'Lokasi (Cabang)',
                    controller: _locationController,
                  ),
                  CustomTextField(
                    label: 'Deskripsi',
                    controller: _descController,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _saveCar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Simpan Data Mobil'),
                  ),
                ],
              ),
            ),
    );
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Wajib diisi' : null;
  }

  String? _intValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Wajib diisi';
    return int.tryParse(value.trim()) == null ? 'Harus angka' : null;
  }

  String? _doubleValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Wajib diisi';
    return double.tryParse(value.trim()) == null ? 'Harus angka' : null;
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(item.toUpperCase()),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
