import 'package:flutter/material.dart';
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
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }

  // ── POST /api/hostels ────────────────────────────────────────────────────────
  Future<void> _addHostel() async {
    // Validate required fields
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Please enter the hostel name'); return;
    }
    if (_cityCtrl.text.trim().isEmpty) {
      _snack('Please enter the city'); return;
    }
    if (_addressCtrl.text.trim().isEmpty) {
      _snack('Please enter the address'); return;
    }
    if (_priceCtrl.text.trim().isEmpty) {
      _snack('Please enter the price'); return;
    }
    if (_totalRoomsCtrl.text.trim().isEmpty) {
      _snack('Please enter total rooms'); return;
    }
    if (_availableRoomsCtrl.text.trim().isEmpty) {
      _snack('Please enter available rooms'); return;
    }
    if (_descriptionCtrl.text.trim().isEmpty) {
      _snack('Please enter a description'); return;
    }

    final price          = double.tryParse(_priceCtrl.text.trim());
    final totalRooms     = int.tryParse(_totalRoomsCtrl.text.trim());
    final availableRooms = int.tryParse(_availableRoomsCtrl.text.trim());

    if (price == null)          { _snack('Price must be a valid number'); return; }
    if (totalRooms == null)     { _snack('Total rooms must be a valid number'); return; }
    if (availableRooms == null) { _snack('Available rooms must be a valid number'); return; }

    setState(() => _isLoading = true);

    try {
      // ── Key fix: send address and city as FLAT fields, not location[address] ──
      // The backend controller reads: const { address, city, ... } = req.body
      // NOT location.address — so we must NOT nest them.
      await ApiService.post('/hostels', {
        'name':           _nameCtrl.text.trim(),
        'description':    _descriptionCtrl.text.trim(),
        'address':        _addressCtrl.text.trim(),   // ← flat, not location[address]
        'city':           _cityCtrl.text.trim(),       // ← flat, not location[city]
        'state':          '',
        'price':          price,
        'genderType':     _genderType,
        'totalRooms':     totalRooms,
        'availableRooms': availableRooms,
        'amenities':      _amenitiesCtrl.text.trim(), // backend splits by comma
      });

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
                decoration: _inputDec('Price Per Month (Rs.) *', Icons.money),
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

              // Gender type dropdown
              DropdownButtonFormField<String>(
                value: _genderType,
                decoration: InputDecoration(
                  labelText: 'Gender Type *',
                  prefixIcon: const Icon(Icons.person_outline,
                      color: Color(0xff7c3aed)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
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
                decoration: _inputDec(
                  'Amenities (comma separated)',
                  Icons.checklist,
                ).copyWith(hintText: 'e.g. Wi-Fi, Hot Water, Laundry'),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description *',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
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
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Add Hostel',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}