import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // Stats
  int _totalUsers    = 0;
  int _totalBookings = 0;
  int _totalOwners   = 0;
  bool _statsLoading = true;

  // KYC
  List<dynamic> _kycList    = [];
  bool _kycLoading          = true;

  // All bookings
  List<dynamic> _allBookings    = [];
  bool _bookingsLoading         = true;
  String _bookingFilter         = 'all';

  // Contacts
  List<dynamic> _contacts    = [];
  bool _contactsLoading      = true;

  // Owners list
  List<dynamic> _owners   = [];
  bool _ownersLoading     = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _tabs.addListener(() {
      // Lazy-load tabs on first visit
      if (_tabs.index == 1 && _kycList.isEmpty && !_kycLoading) _loadKYC();
      if (_tabs.index == 2 && _allBookings.isEmpty && !_bookingsLoading) _loadAllBookings();
      if (_tabs.index == 3 && _contacts.isEmpty && !_contactsLoading) _loadContacts();
      if (_tabs.index == 4 && _owners.isEmpty && !_ownersLoading) _loadOwners();
    });
    _loadStats();
    _loadKYC();
    _loadAllBookings();
    _loadContacts();
    _loadOwners();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // ── Stats ────────────────────────────────────────────────────────────────
  Future<void> _loadStats() async {
    setState(() => _statsLoading = true);
    try {
      final results = await Future.wait([
        UserService.getAllUsers(),
        BookingService.getAllBookings(),
        UserService.getOwners(),
      ]);
      setState(() {
        _totalUsers    = (results[0]).length;
        _totalBookings = (results[1]).length;
        _totalOwners   = (results[2]).length;
      });
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load stats.');
    } finally {
      if (mounted) setState(() => _statsLoading = false);
    }
  }

  // ── KYC ─────────────────────────────────────────────────────────────────
  Future<void> _loadKYC() async {
    setState(() => _kycLoading = true);
    try {
      final list = await UserService.getKYCApplications(status: 'pending');
      setState(() => _kycList = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load KYC applications.');
    } finally {
      if (mounted) setState(() => _kycLoading = false);
    }
  }

  Future<void> _reviewKYC(String userId, String status,
      {String reason = ''}) async {
    try {
      await UserService.reviewKYC(userId, status, rejectionReason: reason);
      _snack(status == 'approved' ? 'KYC approved' : 'KYC rejected');
      _loadKYC();
      _loadStats();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _showRejectDialog(String userId) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Reject KYC'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Rejection reason (optional)',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _reviewKYC(userId, 'rejected', reason: ctrl.text.trim());
            },
            child: const Text('Reject',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ── All Bookings ─────────────────────────────────────────────────────────
  Future<void> _loadAllBookings() async {
    setState(() => _bookingsLoading = true);
    try {
      final list = await BookingService.getAllBookings();
      setState(() => _allBookings = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load bookings.');
    } finally {
      if (mounted) setState(() => _bookingsLoading = false);
    }
  }

  Future<void> _updateBookingStatus(String bookingId, String status) async {
    try {
      await BookingService.updateBookingStatus(bookingId, status);
      _snack('Booking $status');
      _loadAllBookings();
      _loadStats();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  List<dynamic> get _filteredBookings {
    if (_bookingFilter == 'all') return _allBookings;
    return _allBookings.where((b) => b['status'] == _bookingFilter).toList();
  }

  // ── Contacts ─────────────────────────────────────────────────────────────
  Future<void> _loadContacts() async {
    setState(() => _contactsLoading = true);
    try {
      final data = await ApiService.get('/contact');
      setState(() => _contacts = data['contacts'] ?? []);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load contact requests.');
    } finally {
      if (mounted) setState(() => _contactsLoading = false);
    }
  }

  Future<void> _replyToContact(Map<String, dynamic> contact) async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Reply to Request',
                style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(contact['subject'] ?? '',
                style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black45,
                    fontWeight: FontWeight.normal)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show the user's original message
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                contact['message'] ?? '',
                style: const TextStyle(color: Colors.black54, fontSize: 13),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 14),
            const Text('Your reply',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: ctrl,
              maxLines: 5,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Type your response here...',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '',
              style: TextStyle(color: Colors.black38, fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff6c3df4),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );

    if (confirmed == null || confirmed.isEmpty) return;

    try {
      await ApiService.post('/contact/${contact['_id']}/reply', {
        'replyMessage': confirmed,
      });
      _snack('Reply sent to ${contact['email']}');
      _loadContacts();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  // ── Owners ───────────────────────────────────────────────────────────────
  Future<void> _loadOwners() async {
    setState(() => _ownersLoading = true);
    try {
      final list = await UserService.getOwners();
      setState(() => _owners = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load owners.');
    } finally {
      if (mounted) setState(() => _ownersLoading = false);
    }
  }

  Future<void> _deleteOwner(String ownerId, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Remove Owner'),
        content: Text('Remove "$name"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await UserService.deleteOwner(ownerId);
      _snack('Owner removed');
      _loadOwners();
      _loadStats();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  // ── Misc ─────────────────────────────────────────────────────────────────
  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _viewKycDocument(String kycPath) {
    final url = ApiService.imageUrl(kycPath);
    final isImage = RegExp(r'\.(jpg|jpeg|png|webp)$', caseSensitive: false)
        .hasMatch(kycPath);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('KYC Document',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 10),
              if (isImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('Could not load document.'))),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.picture_as_pdf,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 8),
                      Text(kycPath.split('/').last,
                          style: const TextStyle(fontSize: 13)),
                      const SizedBox(height: 8),
                      SelectableText(url,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.blue)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ── Header ───────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                22, MediaQuery.of(context).padding.top + 16, 22, 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff6c3df4),
                  Color(0xff9b2ff3),
                  Color(0xffc238e7),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Admin Dashboard',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white70),
                      onPressed: _logout,
                    ),
                  ],
                ),
                const Text(
                  'Manage users, hostels, bookings & KYC',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),

                // Stats chips
                _statsLoading
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: Center(
                            child: CircularProgressIndicator(
                                color: Colors.white)),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            _statChip('Users',    _totalUsers,    Icons.people),
                            const SizedBox(width: 8),
                            _statChip('Bookings', _totalBookings, Icons.book_online),
                            const SizedBox(width: 8),
                            _statChip('Owners',   _totalOwners,   Icons.person_pin),
                            const SizedBox(width: 8),
                            _statChip('KYC',      _kycList.length, Icons.pending_actions),
                          ],
                        ),
                      ),

                // Tabs
                TabBar(
                  controller: _tabs,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  indicatorColor: Colors.white,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    const Tab(text: 'Overview'),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('KYC'),
                          if (_kycList.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_kycList.length}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Tab(text: 'Bookings'),
                    const Tab(text: 'Contacts'),
                    const Tab(text: 'Owners'),
                  ],
                ),
              ],
            ),
          ),

          // ── Tab views ────────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _buildOverviewTab(),
                _buildKycTab(),
                _buildBookingsTab(),
                _buildContactsTab(),
                _buildOwnersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Overview Tab ──────────────────────────────────────────────────────────
  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _overviewCard('Total Users',    _statsLoading ? '–' : '$_totalUsers',
              Icons.people, const Color(0xff6c4df6)),
          _overviewCard('Total Bookings', _statsLoading ? '–' : '$_totalBookings',
              Icons.book_online, Colors.teal),
          _overviewCard('Hostel Owners',  _statsLoading ? '–' : '$_totalOwners',
              Icons.person_pin, Colors.orange),
          _overviewCard('KYC Pending',    _kycLoading ? '–' : '${_kycList.length}',
              Icons.pending_actions, Colors.red),
        ],
      ),
    );
  }

  // ── KYC Tab ───────────────────────────────────────────────────────────────
  Widget _buildKycTab() {
    if (_kycLoading) return const Center(child: CircularProgressIndicator());
    if (_kycList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            const Text('No pending KYC applications',
                style: TextStyle(color: Colors.black38)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadKYC,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _kycList.length,
        itemBuilder: (context, i) {
          final owner = Map<String, dynamic>.from(_kycList[i] as Map);
          final name     = owner['name'] ?? '';
          final email    = owner['email'] ?? '';
          final business = owner['businessName'] ?? '';
          final address  = owner['businessAddress'] ?? '';
          final kycDoc   = owner['kycDocument'] ?? '';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            const Color(0xff6c4df6).withValues(alpha: 0.1),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'O',
                          style: const TextStyle(
                              color: Color(0xff6c4df6),
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            Text(email,
                                style: const TextStyle(
                                    color: Colors.black45, fontSize: 13)),
                          ],
                        ),
                      ),
                      _pill('Pending', Colors.orange),
                    ],
                  ),
                  if (business.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Business: $business',
                        style: const TextStyle(fontSize: 13)),
                  ],
                  if (address.isNotEmpty)
                    Text('Address: $address',
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54)),
                  if (kycDoc.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _viewKycDocument(kycDoc),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xff6c4df6).withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xff6c4df6).withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.insert_drive_file_outlined,
                                color: Color(0xff6c4df6), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                kycDoc.split('/').last,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xff6c4df6),
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            const Icon(Icons.open_in_new,
                                color: Color(0xff6c4df6), size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _reviewKYC(owner['_id'], 'approved'),
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Approve'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showRejectDialog(owner['_id']),
                          icon: const Icon(Icons.close, size: 16),
                          label: const Text('Reject'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Bookings Tab ──────────────────────────────────────────────────────────
  Widget _buildBookingsTab() {
    if (_bookingsLoading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Filter chips
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in [
                  ('all', 'All'),
                  ('pending', 'Pending'),
                  ('approved', 'Approved'),
                  ('rejected', 'Rejected'),
                  ('cancelled', 'Cancelled'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: _bookingFilter == f.$1,
                      onSelected: (_) =>
                          setState(() => _bookingFilter = f.$1),
                      selectedColor: const Color(0xff6c4df6),
                      labelStyle: TextStyle(
                        color: _bookingFilter == f.$1
                            ? Colors.white
                            : Colors.black54,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        Expanded(
          child: _filteredBookings.isEmpty
              ? const Center(
                  child: Text('No bookings',
                      style: TextStyle(color: Colors.black38)))
              : RefreshIndicator(
                  onRefresh: _loadAllBookings,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _filteredBookings.length,
                    itemBuilder: (context, i) {
                      final b = Map<String, dynamic>.from(
                          _filteredBookings[i] as Map);
                      final hostel = b['hostel'] as Map? ?? {};
                      final user   = b['user'] as Map? ?? {};
                      final status = b['status'] ?? 'pending';
                      final checkIn  = b['checkIn']?.toString().substring(0, 10) ?? '';
                      final checkOut = b['checkOut']?.toString().substring(0, 10) ?? '';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(hostel['name'] ?? 'Hostel',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15)),
                                        Text(user['name'] ?? 'User',
                                            style: const TextStyle(
                                                color: Colors.black54,
                                                fontSize: 13)),
                                        Text('$checkIn → $checkOut',
                                            style: const TextStyle(
                                                color: Colors.black45,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      _statusBadge(status),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rs. ${b['totalPrice'] ?? 0}',
                                        style: const TextStyle(
                                            color: Color(0xff6c4df6),
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (status == 'pending') ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            _updateBookingStatus(
                                                b['_id'], 'approved'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets
                                              .symmetric(vertical: 8),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      10)),
                                        ),
                                        child: const Text('Approve'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _updateBookingStatus(
                                                b['_id'], 'rejected'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(
                                              color: Colors.red),
                                          padding: const EdgeInsets
                                              .symmetric(vertical: 8),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      10)),
                                        ),
                                        child: const Text('Reject'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // ── Contacts Tab ──────────────────────────────────────────────────────────
  Widget _buildContactsTab() {
    if (_contactsLoading) return const Center(child: CircularProgressIndicator());
    if (_contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mail_outline, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            const Text('No contact requests',
                style: TextStyle(color: Colors.black38)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadContacts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _contacts.length,
        itemBuilder: (context, i) {
          final c      = Map<String, dynamic>.from(_contacts[i] as Map);
          final name    = c['name'] ?? '';
          final email   = c['email'] ?? '';
          final subject = c['subject'] ?? '';
          final message = c['message'] ?? '';
          final status  = c['status'] ?? 'new';
          final resolved = status == 'replied';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            Text(email,
                                style: const TextStyle(
                                    color: Colors.black45, fontSize: 12)),
                          ],
                        ),
                      ),
                      _pill(
                        resolved ? 'Replied' : (status == 'read' ? 'Read' : 'New'),
                        resolved ? Colors.green : (status == 'read' ? Colors.blue : Colors.orange),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(subject,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(message,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 13, height: 1.4)),
                  // Show the admin's reply if one was sent
                  if ((c['adminReply'] as String? ?? '').isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xff6c4df6).withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xff6c4df6).withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.reply, size: 13, color: Color(0xff6c4df6)),
                              SizedBox(width: 4),
                              Text('Admin reply',
                                  style: TextStyle(
                                      color: Color(0xff6c4df6),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(c['adminReply'],
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                  if (!resolved) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await ApiService.put('/contact/${c['_id']}', {'status': 'read'});
                              _loadContacts();
                            },
                            icon: const Icon(Icons.mark_email_read_outlined, size: 15),
                            label: const Text('Mark Read'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.blue,
                              side: const BorderSide(color: Colors.blue),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _replyToContact(c),
                            icon: const Icon(Icons.reply, size: 15),
                            label: const Text('Reply'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff6c3df4),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Owners Tab ────────────────────────────────────────────────────────────
  Widget _buildOwnersTab() {
    if (_ownersLoading) return const Center(child: CircularProgressIndicator());
    if (_owners.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            const Text('No owners registered',
                style: TextStyle(color: Colors.black38)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadOwners,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _owners.length,
        itemBuilder: (context, i) {
          final owner    = Map<String, dynamic>.from(_owners[i] as Map);
          final name      = owner['name'] ?? '';
          final email     = owner['email'] ?? '';
          final business  = owner['businessName'] ?? '';
          final kycStatus = owner['kycStatus'] ?? 'pending';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor:
                    const Color(0xff6c4df6).withValues(alpha: 0.1),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'O',
                  style: const TextStyle(
                      color: Color(0xff6c4df6),
                      fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(email,
                      style: const TextStyle(fontSize: 12)),
                  if (business.isNotEmpty)
                    Text('Business: $business',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black45)),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pill(
                    kycStatus == 'approved' ? 'KYC ✓' : 'KYC $kycStatus',
                    kycStatus == 'approved' ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteOwner(owner['_id'], name),
                    tooltip: 'Remove owner',
                  ),
                ],
              ),
              isThreeLine: business.isNotEmpty,
            ),
          );
        },
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────
  Widget _statChip(String label, int count, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 3),
            Text('$count',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900)),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _overviewCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.black54, fontSize: 13)),
              Text(value,
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final cfg = {
      'pending':   (Colors.orange, 'Pending'),
      'approved':  (Colors.green,  'Approved'),
      'rejected':  (Colors.red,    'Rejected'),
      'cancelled': (Colors.grey,   'Cancelled'),
    };
    final c = cfg[status] ?? (Colors.grey, status);
    return _pill(c.$2, c.$1);
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}