import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_service.dart';

class AddHostelScreen extends StatefulWidget {
  const AddHostelScreen({super.key});

  @override
  State<AddHostelScreen> createState() => _AddHostelScreenState();
}

class _AddHostelScreenState extends State<AddHostelScreen> {
  final _nameCtrl           = TextEditingController();
  final _addressCtrl        = TextEditingController();
  final _cityCtrl           = TextEditingController();
  final _priceCtrl          = TextEditingController();
  final _totalRoomsCtrl     = TextEditingController();
  final _availableRoomsCtrl = TextEditingController();
  final _descriptionCtrl    = TextEditingController();
  final _amenitiesCtrl      = TextEditingController();

  String _genderType = 'co-ed';
  bool _isLoading = false;

  // ── Hostel images ────────────────────────────────────────────────────────────
  final List<File> _pickedImages = [];
  static const int _maxImages = 5;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _priceCtrl.dispose();
    _totalRoomsCtrl.dispose();
    _availableRoomsCtrl.dispose();
    _descriptionCtrl.dispose();
    _amenitiesCtrl.dispose();
    super.dispose();
  }

  // ── Pick hostel images ───────────────────────────────────────────────────────
  Future<void> _pickImages() async {
    final remaining = _maxImages - _pickedImages.length;
    if (remaining <= 0) {
      _snack('Maximum $_maxImages images allowed');
      return;
    }
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null) return;

    final newFiles = result.files
        .where((f) => f.path != null)
        .take(remaining)
        .map((f) => File(f.path!))
        .toList();

    setState(() => _pickedImages.addAll(newFiles));
  }

  void _removeImage(int index) {
    setState(() => _pickedImages.removeAt(index));
  }

  InputDecoration _inputDec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xff7c3aed)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xff7c3aed), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }

  // ── Validate all fields ──────────────────────────────────────────────────────
  String? _validate() {
    if (_nameCtrl.text.trim().isEmpty)         return 'Please enter the hostel name';
    if (_cityCtrl.text.trim().isEmpty)         return 'Please enter the city';
    if (_addressCtrl.text.trim().isEmpty)      return 'Please enter the address';
    if (_priceCtrl.text.trim().isEmpty)        return 'Please enter the price';
    if (_totalRoomsCtrl.text.trim().isEmpty)   return 'Please enter total rooms';
    if (_availableRoomsCtrl.text.trim().isEmpty) return 'Please enter available rooms';
    if (_descriptionCtrl.text.trim().isEmpty)  return 'Please enter a description';

    final price          = double.tryParse(_priceCtrl.text.trim());
    final totalRooms     = int.tryParse(_totalRoomsCtrl.text.trim());
    final availableRooms = int.tryParse(_availableRoomsCtrl.text.trim());

    if (price == null || price <= 0)           return 'Price must be a valid positive number';
    if (totalRooms == null || totalRooms <= 0) return 'Total rooms must be a valid positive number';
    if (availableRooms == null || availableRooms < 0) return 'Available rooms must be 0 or more';
    if (availableRooms > totalRooms)           return 'Available rooms cannot exceed total rooms';
    if (_pickedImages.isEmpty)                 return 'Please add at least one hostel photo';
    return null;
  }

  // ── POST /api/hostels ────────────────────────────────────────────────────────
  Future<void> _addHostel() async {
    final err = _validate();
    if (err != null) { _snack(err); return; }

    setState(() => _isLoading = true);

    try {
      // Upload with multipart (images + text fields)
      await ApiService.postMultipart(
        '/hostels',
        fields: {
          'name':           _nameCtrl.text.trim(),
          'description':    _descriptionCtrl.text.trim(),
          'address':        _addressCtrl.text.trim(),
          'city':           _cityCtrl.text.trim(),
          'state':          '',
          'price':          _priceCtrl.text.trim(),
          'genderType':     _genderType,
          'totalRooms':     _totalRoomsCtrl.text.trim(),
          'availableRooms': _availableRoomsCtrl.text.trim(),
          'amenities':      _amenitiesCtrl.text.trim(),
        },
        multiFiles: _pickedImages,
        fileField: 'images',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hostel added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not connect to server. Check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Hostel')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: _inputDec('Hostel Name *', Icons.home),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _addressCtrl,
                decoration: _inputDec('Street Address *', Icons.location_on),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _cityCtrl,
                decoration: _inputDec('City *', Icons.location_city),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDec('Price Per Day (Rs.) *', Icons.money),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _totalRoomsCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDec('Total Rooms *', Icons.bed),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _availableRoomsCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDec('Available Rooms *', Icons.bedroom_parent),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                initialValue: _genderType,
                decoration: InputDecoration(
                  labelText: 'Gender Type *',
                  prefixIcon: const Icon(Icons.person_outline, color: Color(0xff7c3aed)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                items: const [
                  DropdownMenuItem(value: 'co-ed',  child: Text('Co-Ed')),
                  DropdownMenuItem(value: 'male',   child: Text('Male Only')),
                  DropdownMenuItem(value: 'female', child: Text('Female Only')),
                ],
                onChanged: (v) => setState(() => _genderType = v!),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _amenitiesCtrl,
                decoration: _inputDec('Amenities (comma separated)', Icons.checklist)
                    .copyWith(hintText: 'e.g. Wi-Fi, Hot Water, Laundry'),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 20),

              // ── Hostel Photos ───────────────────────────────────────────────
              const Text(
                'Hostel Photos *',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xff111827)),
              ),
              const SizedBox(height: 4),
              Text(
                'Add up to $_maxImages photos of your hostel',
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
              const SizedBox(height: 10),

              // Preview grid
              if (_pickedImages.isNotEmpty) ...[
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _pickedImages.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _pickedImages[i],
                              height: 100,
                              width: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2, right: 2,
                            child: GestureDetector(
                              onTap: () => _removeImage(i),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(3),
                                child: const Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xff6c4df6).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _pickedImages.isEmpty
                          ? Colors.red.shade300
                          : const Color(0xff6c4df6).withValues(alpha: 0.3),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: _pickedImages.isEmpty
                            ? Colors.red.shade400
                            : const Color(0xff6c4df6),
                        size: 32,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _pickedImages.isEmpty
                            ? 'Tap to add hostel photos (required)'
                            : '${_pickedImages.length}/$_maxImages photos added — tap to add more',
                        style: TextStyle(
                          color: _pickedImages.isEmpty
                              ? Colors.red.shade400
                              : const Color(0xff6c4df6),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addHostel,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(15),
                    backgroundColor: const Color(0xff6c4df6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Add Hostel', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
