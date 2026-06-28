import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/hostel_service.dart';
import '../services/api_service.dart';
import 'add_hostel_screen.dart';

class OwnerHostelsScreen extends StatefulWidget {
  const OwnerHostelsScreen({super.key});

  @override
  State<OwnerHostelsScreen> createState() => _OwnerHostelsScreenState();
}

class _OwnerHostelsScreenState extends State<OwnerHostelsScreen> {
  List<dynamic> _hostels = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHostels();
  }

  Future<void> _loadHostels() async {
    setState(() => _loading = true);
    try {
      final list = await HostelService.getMyHostels();
      setState(() => _hostels = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load your hostels.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteHostel(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Hostel'),
        content: Text('Are you sure you want to delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await HostelService.deleteHostel(id);
      _snack('Hostel deleted');
      _loadHostels();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _openEditSheet(Map<String, dynamic> hostel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditHostelSheet(
        hostel: hostel,
        onSaved: _loadHostels,
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _verifColor(String status) {
    switch (status) {
      case 'verified':  return const Color(0xff10b981);
      case 'rejected':  return const Color(0xffef4444);
      default:          return const Color(0xfff59e0b);
    }
  }

  IconData _verifIcon(String status) {
    switch (status) {
      case 'verified':  return Icons.verified;
      case 'rejected':  return Icons.cancel_outlined;
      default:          return Icons.pending_outlined;
    }
  }

  String _verifLabel(String status) {
    switch (status) {
      case 'verified':  return 'Verified';
      case 'rejected':  return 'Rejected';
      default:          return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f7ff),
      body: Column(
        children: [
          // ── Gradient header ───────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                22, MediaQuery.of(context).padding.top + 16, 22, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff6c3df4), Color(0xff9b2ff3), Color(0xffc238e7)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Hostels',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900)),
                      Text('Manage your listings',
                          style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _loadHostels,
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),

          // ── Stats strip ───────────────────────────────────────────────────
          if (!_loading && _hostels.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                children: [
                  _statPill('${_hostels.length}', 'Total', Icons.home_work, const Color(0xff6c4df6)),
                  const SizedBox(width: 10),
                  _statPill(
                    '${_hostels.where((h) => (h['verificationStatus'] ?? '') == 'verified').length}',
                    'Verified',
                    Icons.verified,
                    Colors.green,
                  ),
                  const SizedBox(width: 10),
                  _statPill(
                    '${_hostels.fold<int>(0, (s, h) => s + ((h['availableRooms'] as num?)?.toInt() ?? 0))}',
                    'Rooms Avail',
                    Icons.bed,
                    Colors.teal,
                  ),
                ],
              ),
            ),

          // ── List ──────────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _hostels.isEmpty
                    ? _emptyState()
                    : RefreshIndicator(
                        onRefresh: _loadHostels,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
                          itemCount: _hostels.length,
                          itemBuilder: (context, i) {
                            final h = Map<String, dynamic>.from(_hostels[i]);
                            return _hostelCard(h);
                          },
                        ),
                      ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddHostelScreen()),
        ).then((_) => _loadHostels()),
        backgroundColor: const Color(0xff6c3df4),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Hostel',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _hostelCard(Map<String, dynamic> h) {
    final loc     = h['location'] as Map? ?? {};
    final images  = h['images'] as List? ?? [];
    final name    = h['name'] ?? '';
    final city    = loc['city'] ?? '';
    final address = loc['address'] ?? '';
    final price   = h['price'] ?? 0;
    final avail   = h['availableRooms'] ?? 0;
    final total   = h['totalRooms'] ?? 0;
    final vstatus = h['verificationStatus'] ?? 'pending';
    final gender  = h['genderType'] ?? '';
    final rating  = (h['rating'] as num?)?.toStringAsFixed(1) ?? '0.0';

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image + verification badge ──────────────────────────────────
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: images.isNotEmpty
                    ? Image.network(
                        ApiService.imageUrl(images.first as String),
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imgFallback(),
                      )
                    : _imgFallback(),
              ),
              // Verification badge
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_verifIcon(vstatus), color: _verifColor(vstatus), size: 13),
                      const SizedBox(width: 5),
                      Text(_verifLabel(vstatus),
                          style: TextStyle(
                              color: _verifColor(vstatus),
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              // Gender badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xff6c4df6).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    gender == 'co-ed' ? 'Co-Ed' : gender == 'male' ? 'Male' : 'Female',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          // ── Info section ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.black38),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        address.isNotEmpty ? '$address, $city' : city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.black45, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Stats chips — Wrap prevents overflow when price is long
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _infoChip(Icons.money, 'Rs. $price/mo', const Color(0xff6c4df6)),
                    _infoChip(Icons.bed_outlined, '$avail/$total rooms',
                        avail > 0 ? Colors.green : Colors.red),
                    _infoChip(Icons.star, rating, Colors.amber),
                  ],
                ),
              ],
            ),
          ),

          // ── Action buttons ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openEditSheet(h),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xff6c4df6),
                      side: const BorderSide(color: Color(0xff6c4df6)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteHostel(h['_id'], name),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgFallback() {
    return Container(
      height: 160,
      width: double.infinity,
      color: const Color(0xffeee9ff),
      child: const Center(
        child: Icon(Icons.home_work, size: 60, color: Color(0xff6c4df6)),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _statPill(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        color: color, fontSize: 16, fontWeight: FontWeight.w900)),
                Text(label,
                    style: TextStyle(
                        color: color.withOpacity(0.7), fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.home_work_outlined,
                  size: 50, color: Color(0xff6c4df6)),
            ),
            const SizedBox(height: 20),
            const Text('No hostels yet',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xff111827))),
            const SizedBox(height: 10),
            const Text(
              'Tap the button below to add your first hostel listing',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black45, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Edit Hostel Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _EditHostelSheet extends StatefulWidget {
  final Map<String, dynamic> hostel;
  final VoidCallback onSaved;

  const _EditHostelSheet({required this.hostel, required this.onSaved});

  @override
  State<_EditHostelSheet> createState() => _EditHostelSheetState();
}

class _EditHostelSheetState extends State<_EditHostelSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _totalRoomsCtrl;
  late final TextEditingController _availRoomsCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _amenitiesCtrl;
  late String _genderType;

  final List<File> _newImages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final loc = widget.hostel['location'] as Map? ?? {};
    final amenities = widget.hostel['amenities'] as List? ?? [];

    _nameCtrl        = TextEditingController(text: widget.hostel['name'] ?? '');
    _addressCtrl     = TextEditingController(text: loc['address'] ?? '');
    _cityCtrl        = TextEditingController(text: loc['city'] ?? '');
    _priceCtrl       = TextEditingController(text: '${widget.hostel['price'] ?? ''}');
    _totalRoomsCtrl  = TextEditingController(text: '${widget.hostel['totalRooms'] ?? ''}');
    _availRoomsCtrl  = TextEditingController(text: '${widget.hostel['availableRooms'] ?? ''}');
    _descCtrl        = TextEditingController(text: widget.hostel['description'] ?? '');
    _amenitiesCtrl   = TextEditingController(text: amenities.join(', '));
    _genderType      = widget.hostel['genderType'] ?? 'co-ed';
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _addressCtrl.dispose(); _cityCtrl.dispose();
    _priceCtrl.dispose(); _totalRoomsCtrl.dispose(); _availRoomsCtrl.dispose();
    _descCtrl.dispose(); _amenitiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true);
    if (result == null) return;
    final newFiles = result.files.where((f) => f.path != null).map((f) => File(f.path!)).toList();
    setState(() => _newImages.addAll(newFiles));
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) { _snack('Name is required'); return; }

    setState(() => _isLoading = true);
    try {
      final amenitiesList = _amenitiesCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      await HostelService.updateHostel(
        widget.hostel['_id'],
        name:           _nameCtrl.text.trim(),
        description:    _descCtrl.text.trim(),
        address:        _addressCtrl.text.trim(),
        city:           _cityCtrl.text.trim(),
        price:          double.tryParse(_priceCtrl.text.trim()),
        genderType:     _genderType,
        totalRooms:     int.tryParse(_totalRoomsCtrl.text.trim()),
        availableRooms: int.tryParse(_availRoomsCtrl.text.trim()),
        amenities:      amenitiesList,
        newImages:      _newImages.isNotEmpty ? _newImages : null,
      );

      if (!mounted) return;
      Navigator.pop(context);
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hostel updated!'), backgroundColor: Colors.green),
      );
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not save changes. Check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600));
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xff7c3aed), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xff7c3aed), width: 2)),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      maxChildSize: 0.97,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Hostel',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        Text('Update your listing details',
                            style: TextStyle(color: Colors.black45, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Form
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(22),
                children: [
                  TextField(controller: _nameCtrl, decoration: _dec('Hostel Name *', Icons.home)),
                  const SizedBox(height: 14),
                  TextField(controller: _addressCtrl, decoration: _dec('Street Address', Icons.location_on)),
                  const SizedBox(height: 14),
                  TextField(controller: _cityCtrl, decoration: _dec('City', Icons.location_city)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _dec('Price per Month (Rs.)', Icons.money),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _totalRoomsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _dec('Total Rooms', Icons.bed),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _availRoomsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _dec('Available', Icons.bedroom_parent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _genderType,
                    decoration: _dec('Gender Type', Icons.person_outline),
                    items: const [
                      DropdownMenuItem(value: 'co-ed',  child: Text('Co-Ed')),
                      DropdownMenuItem(value: 'male',   child: Text('Male Only')),
                      DropdownMenuItem(value: 'female', child: Text('Female Only')),
                    ],
                    onChanged: (v) => setState(() => _genderType = v!),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _amenitiesCtrl,
                    decoration: _dec('Amenities (comma separated)', Icons.checklist),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 4,
                    decoration: _dec('Description', Icons.description).copyWith(
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // New images picker
                  const Text('Add New Photos (optional)',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 8),
                  if (_newImages.isNotEmpty) ...[
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _newImages.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_newImages[i],
                                    height: 90, width: 90, fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 2, right: 2,
                                child: GestureDetector(
                                  onTap: () => setState(() => _newImages.removeAt(i)),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                        color: Colors.red, shape: BoxShape.circle),
                                    padding: const EdgeInsets.all(3),
                                    child: const Icon(Icons.close,
                                        color: Colors.white, size: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  GestureDetector(
                    onTap: _pickImages,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xff6c4df6).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xff6c4df6).withOpacity(0.25),
                            style: BorderStyle.solid),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              color: Color(0xff6c4df6)),
                          SizedBox(width: 8),
                          Text('Tap to add more photos',
                              style: TextStyle(
                                  color: Color(0xff6c4df6),
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff6c3df4),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20, width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Save Changes',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}