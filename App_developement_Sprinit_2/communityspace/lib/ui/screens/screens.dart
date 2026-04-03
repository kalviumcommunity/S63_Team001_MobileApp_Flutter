import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Center(
        child: auth.loading
            ? const CircularProgressIndicator()
            : Icon(
                auth.currentUser == null ? Icons.login : Icons.home,
                color: Theme.of(context).colorScheme.primary,
              ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();

    setState(() => _busy = true);
    try {
      await auth.signIn(_emailCtrl.text, _passCtrl.text);
      if (!context.mounted) return;
      context.go('/home');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => ValidatorsEx.required(v, fieldName: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextFormField(
                controller: _passCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) =>
                    ValidatorsEx.minLength(v, 6, fieldName: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(),
                        )
                      : const Text('Login'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => context.go('/auth/register'),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _flatCtrl = TextEditingController();
  final _towerCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _busy = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _flatCtrl.dispose();
    _towerCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    setState(() => _busy = true);
    try {
      await auth.signUp(
        email: _emailCtrl.text,
        password: _passCtrl.text,
        name: _nameCtrl.text,
        flatNumber: _flatCtrl.text,
        tower: _towerCtrl.text,
        phone: _phoneCtrl.text,
      );
      if (!context.mounted) return;
      context.go('/home');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => ValidatorsEx.required(v, fieldName: 'Name'),
              ),
              TextFormField(
                controller: _flatCtrl,
                decoration: const InputDecoration(labelText: 'Flat Number'),
                validator: (v) =>
                    ValidatorsEx.required(v, fieldName: 'Flat Number'),
              ),
              TextFormField(
                controller: _towerCtrl,
                decoration: const InputDecoration(labelText: 'Tower'),
                validator: (v) =>
                    ValidatorsEx.required(v, fieldName: 'Tower'),
              ),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => ValidatorsEx.required(v, fieldName: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextFormField(
                controller: _passCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) =>
                    ValidatorsEx.minLength(v, 6, fieldName: 'Password'),
                obscureText: true,
              ),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: (v) => ValidatorsEx.required(v, fieldName: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(),
                        )
                      : const Text('Create account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final spacesProvider = context.watch<SpaceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.currentUser == null
            ? 'CommunitySpace'
            : 'Hi, ${auth.currentUser!.name}'),
        actions: [
          IconButton(
            onPressed: () {
              // Placeholder: notifications are handled via FCM/local.
              context.go('/my-bookings');
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      floatingActionButton: auth.currentUser?.isAdmin == true
          ? FloatingActionButton(
              onPressed: () => context.go('/admin/spaces/add'),
              child: const Icon(Icons.add),
            )
          : null,
      body: spacesProvider.loading
          ? ListView.builder(
              itemCount: 6,
              itemBuilder: (context, i) => const Card(
                child: ListTile(
                  title: SizedBox(width: 160, height: 14),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: spacesProvider.spaces.length,
              itemBuilder: (context, idx) {
                final space = spacesProvider.spaces[idx];
                return Card(
                  child: ListTile(
                    leading: space.type.isNotEmpty
                        ? Icon(_iconForType(space.type))
                        : const Icon(Icons.place),
                    title: Text(space.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        OccupancyBar(
                          current: space.currentOccupancy,
                          max: space.maxCapacity,
                        ),
                        const SizedBox(height: 8),
                        StatusBadge(status: space.status),
                      ],
                    ),
                    trailing: IconButton(
                      onPressed: () => context.go('/space/${space.id}'),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ),
                );
              },
            ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'gym':
        return Icons.fitness_center;
      case 'hall':
        return Icons.meeting_room;
      case 'parking':
        return Icons.local_parking;
      case 'pool':
        return Icons.water_drop;
      case 'clubhouse':
        return Icons.house;
      default:
        return Icons.place;
    }
  }
}

class SpaceDetailScreen extends StatefulWidget {
  final String spaceId;
  const SpaceDetailScreen({super.key, required this.spaceId});

  @override
  State<SpaceDetailScreen> createState() => _SpaceDetailScreenState();
}

class _SpaceDetailScreenState extends State<SpaceDetailScreen> {
  late final BookingRepository _bookingRepo;

  @override
  void initState() {
    super.initState();
    _bookingRepo = BookingRepository();
  }

  @override
  Widget build(BuildContext context) {
    final spaceProvider = context.watch<SpaceProvider>();
    final spaceList = spaceProvider.spaces
        .where((s) => s.id == widget.spaceId)
        .toList();
    final space = spaceList.isEmpty ? null : spaceList.first;

    if (space == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Space not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(space.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (space.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: space.imageUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: Colors.grey.shade200,
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 110,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: space.maxCapacity == 0
                            ? 0
                            : (space.currentOccupancy / space.maxCapacity)
                                .clamp(0.0, 1.0),
                        strokeWidth: 10,
                        color: _colorFor(space.status),
                        backgroundColor: Colors.grey.shade200,
                      ),
                      Text(
                        '${space.currentOccupancy}/${space.maxCapacity}',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(status: space.status),
                      const SizedBox(height: 10),
                      Text(
                        space.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in space.rules)
                  Chip(
                    label: Text(r),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in space.amenities)
                  Chip(
                    label: Text(a),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTodaysBookings(context, space),
            const SizedBox(height: 20),
            _buildAvailableSlots(context, space),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: space.status == OccupancyStatus.closed
                    ? null
                    : () {
                        if (space.bookingRequired) {
                          context.go('/booking/${space.id}');
                        } else {
                          context.go('/checkin/${space.id}');
                        }
                      },
                child: Text(
                  space.bookingRequired ? 'Book Now' : 'Check In',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(OccupancyStatus status) {
    switch (status) {
      case OccupancyStatus.available:
        return AppColors.statusAvailable;
      case OccupancyStatus.moderate:
        return AppColors.statusModerate;
      case OccupancyStatus.crowded:
        return AppColors.statusCrowded;
      case OccupancyStatus.full:
        return AppColors.statusFull;
      case OccupancyStatus.closed:
        return AppColors.statusClosed;
    }
  }

  Widget _buildTodaysBookings(BuildContext context, SpaceModel space) {
    final now = DateTime.now();
    return FutureBuilder<List<BookingModel>>(
      future: _bookingRepo.getSpaceBookingsForDate(space.id, now),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final bookings = snap.data ?? [];
        if (bookings.isEmpty) {
          return Text(
            'No bookings for today.',
            style: Theme.of(context).textTheme.bodyMedium,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today\'s bookings',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ListView.builder(
              itemCount: bookings.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, idx) {
                final b = bookings[idx];
                final label =
                    '${b.startTime.hour.toString().padLeft(2, '0')}:${b.startTime.minute.toString().padLeft(2, '0')} - ${b.endTime.hour.toString().padLeft(2, '0')}:${b.endTime.minute.toString().padLeft(2, '0')}';
                return ListTile(
                  dense: true,
                  title: Text(label),
                  subtitle: Text('${b.userName} (${b.userFlat})'),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvailableSlots(BuildContext context, SpaceModel space) {
    final date = DateTime.now();
    final slots = _buildSlotsForDay(space, date);
    // For simplicity on detail screen, we show booked slots using today's confirmed bookings.
    return FutureBuilder<List<BookingModel>>(
      future: _bookingRepo.getSpaceBookingsForDate(space.id, date),
      builder: (context, snap) {
        final bookings = snap.data ?? [];
        final bookedStarts = bookings
            .map((b) => DateTime(
                  date.year,
                  date.month,
                  date.day,
                  b.startTime.hour,
                  b.startTime.minute,
                ))
            .toList();

        if (snap.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available time slots',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            TimeSlotPicker(
              slots: slots,
              bookedSlots: bookedStarts,
              onSelected: (dt) {
                if (space.bookingRequired) {
                  context.go('/booking/${space.id}?start=${dt.toIso8601String()}');
                } else {
                  context.go('/checkin/${space.id}');
                }
              },
            ),
          ],
        );
      },
    );
  }

  List<DateTime> _buildSlotsForDay(SpaceModel space, DateTime date) {
    final open = DateUtilsEx.parseTimeOfDayToDate(space.openTime, date);
    final close = DateUtilsEx.parseTimeOfDayToDate(space.closeTime, date);

    final step = Duration(minutes: space.slotDurationMinutes);
    final slots = <DateTime>[];

    for (var t = open; t.isBefore(close); t = t.add(step)) {
      slots.add(t);
    }
    return slots;
  }
}

class BookingScreen extends StatefulWidget {
  final String spaceId;
  const BookingScreen({super.key, required this.spaceId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _bookingRepo = BookingRepository();

  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedSlotStart;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final spaceList = context
        .watch<SpaceProvider>()
        .spaces
        .where((s) => s.id == widget.spaceId)
        .toList();
    final space = spaceList.isEmpty ? null : spaceList.first;

    if (space == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Space not found')),
      );
    }

    final slots = _buildSlotsForDay(space, _selectedDate);
    final step = Duration(minutes: space.slotDurationMinutes);
    final end = _selectedSlotStart == null
        ? null
        : _selectedSlotStart!.add(step);

    return Scaffold(
      appBar: AppBar(
        title: Text('Book: ${space.name}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select date', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedDate.toLocal().toString().split(' ').first,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                FilledButton.tonal(
                  onPressed: _pickDate,
                  child: const Text('Pick'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FutureBuilder<List<BookingModel>>(
              future: _bookingRepo.getSpaceBookingsForDate(widget.spaceId, _selectedDate),
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final bookings = snap.data ?? [];
                final bookedStarts = bookings
                    .where((b) => b.status == BookingStatus.confirmed)
                    .map((b) => DateTime(
                          _selectedDate.year,
                          _selectedDate.month,
                          _selectedDate.day,
                          b.startTime.hour,
                          b.startTime.minute,
                        ))
                    .toList();

                return TimeSlotPicker(
                  slots: slots,
                  bookedSlots: bookedStarts,
                  onSelected: (dt) {
                    setState(() => _selectedSlotStart = dt);
                  },
                  initialSelected: _selectedSlotStart,
                );
              },
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (_selectedSlotStart == null || _busy)
                    ? null
                    : () async {
                        final auth = context.read<AuthProvider>();
                        final me = auth.currentUser;
                        if (me == null) return;
                        setState(() => _busy = true);
                        try {
                          final bookingId = await _bookingRepo.createBooking(
                            spaceId: widget.spaceId,
                            spaceName: space.name,
                            userId: me.uid,
                            userName: me.name,
                            userFlat: me.flatNumber,
                            startTime: _selectedSlotStart!,
                            endTime: end!,
                          );

                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Booked successfully ($bookingId)')),
                          );
                          context.go('/my-bookings');
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(),
                      )
                    : const Text('Confirm Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final max = today.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: today,
      lastDate: max,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedSlotStart = null;
      });
    }
  }

  List<DateTime> _buildSlotsForDay(SpaceModel space, DateTime date) {
    final open = DateUtilsEx.parseTimeOfDayToDate(space.openTime, date);
    final close = DateUtilsEx.parseTimeOfDayToDate(space.closeTime, date);
    final step = Duration(minutes: space.slotDurationMinutes);
    final slots = <DateTime>[];
    for (var t = open; t.isBefore(close); t = t.add(step)) {
      slots.add(t);
    }
    return slots;
  }
}

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final user = auth.currentUser;
      if (user != null) {
        context.read<BookingProvider>().loadMyBookings(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    final myBookings = bookingProvider.myBookings;
    final now = DateTime.now();

    final upcoming = myBookings
        .where((b) =>
            b.status == BookingStatus.confirmed && b.startTime.isAfter(now))
        .toList();
    final past =
        myBookings.where((b) => b.startTime.isBefore(now)).toList();

    if (auth.currentUser == null) {
      return const Scaffold(body: Center(child: Text('Please login')));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
        ),
        body: bookingProvider.loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _BookingsList(
                    bookings: upcoming,
                    allowCancel: true,
                  ),
                  _BookingsList(bookings: past, allowCancel: false),
                ],
              ),
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool allowCancel;
  const _BookingsList({
    required this.bookings,
    required this.allowCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(child: Text('No bookings'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, idx) {
        final b = bookings[idx];
        final dateLabel = b.startTime.toLocal().toString().split(' ').first;
        final timeLabel =
            '${b.startTime.hour.toString().padLeft(2, "0")}:${b.startTime.minute.toString().padLeft(2, "0")}';
        final label = '$dateLabel • $timeLabel';
        return Card(
          child: ListTile(
            title: Text(b.spaceName.isNotEmpty ? b.spaceName : b.spaceId),
            subtitle: Text(label),
            trailing: allowCancel && b.canCancel && b.status == BookingStatus.confirmed
                ? IconButton(
                    onPressed: () async {
                      try {
                        await context
                            .read<BookingProvider>()
                            .cancelBooking(b.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Booking cancelled')),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                    icon: const Icon(Icons.cancel),
                  )
                : const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class CheckinScreen extends StatefulWidget {
  final String spaceId;
  const CheckinScreen({super.key, required this.spaceId});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  String? _activeCheckinId;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final spaceList = context
        .watch<SpaceProvider>()
        .spaces
        .where((s) => s.id == widget.spaceId)
        .toList();
    final space = spaceList.isEmpty ? null : spaceList.first;

    if (space == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Space not found')),
      );
    }

    final canCheckOut = _activeCheckinId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Check in: ${space.name}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(status: space.status),
            const SizedBox(height: 14),
            OccupancyBar(
              current: space.currentOccupancy,
              max: space.maxCapacity,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _busy || canCheckOut
                    ? null
                    : () async {
                        final auth = context.read<AuthProvider>();
                        final me = auth.currentUser;
                        if (me == null) return;

                        setState(() => _busy = true);
                        try {
                          final createdId = await context
                              .read<SpaceProvider>()
                              .checkIn(
                                spaceId: widget.spaceId,
                                checkin: CheckinModel(
                                  id: '',
                                  userId: me.uid,
                                  userName: me.name,
                                  flatNumber: me.flatNumber,
                                  checkInTime: DateTime.now(),
                                  checkOutTime: null,
                                  bookingId: null,
                                ),
                              );

                          if (createdId == null) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Space is full')),
                            );
                            return;
                          }

                          setState(() => _activeCheckinId = createdId);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Checked in')),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                icon: const Icon(Icons.login),
                label: const Text('Check In'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.tonalIcon(
                onPressed: _busy || !canCheckOut
                    ? null
                    : () async {
                        if (_activeCheckinId == null) return;
                        setState(() => _busy = true);
                        try {
                          await context.read<SpaceProvider>().checkOut(
                                spaceId: widget.spaceId,
                                checkinId: _activeCheckinId!,
                              );
                          setState(() => _activeCheckinId = null);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Checked out')),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                icon: const Icon(Icons.logout),
                label: const Text('Check Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final spaceProvider = context.watch<SpaceProvider>();
    final totalSpaces = spaceProvider.spaces.length;

    // For a full implementation, query bookings today + occupancy aggregate from Firestore.
    final totalOccupancy = spaceProvider.spaces.fold<int>(
      0,
      (sum, s) => sum + s.currentOccupancy,
    );

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryCard(title: 'Total Spaces', value: '$totalSpaces'),
          const SizedBox(height: 12),
          _SummaryCard(
            title: 'Total Current Occupancy',
            value: '$totalOccupancy',
          ),
          const SizedBox(height: 12),
          FutureBuilder<int>(
            future: FirebaseFirestore.instance
                .collection('bookings')
                .where('status', isEqualTo: 'confirmed')
                .where('startTime',
                    isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
                .where('startTime',
                    isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
                .get()
                .then((snap) => snap.docs.length),
            builder: (context, snap) {
              final value = snap.hasData ? '${snap.data}' : '—';
              return _SummaryCard(title: 'Active Bookings Today', value: value);
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/admin/spaces'),
            child: const Text('Manage Spaces'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonal(
            onPressed: () => context.go('/my-bookings'),
            child: const Text('View Bookings (User)'),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  const _SummaryCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

class ManageSpacesScreen extends StatelessWidget {
  const ManageSpacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spacesProvider = context.watch<SpaceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Spaces'),
      ),
      body: spacesProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: spacesProvider.spaces.length,
              itemBuilder: (context, idx) {
                final space = spacesProvider.spaces[idx];
                return Card(
                  child: ListTile(
                    title: Text(space.name),
                    subtitle: Text('Type: ${space.type} • Max: ${space.maxCapacity}'),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        Switch(
                          value: space.isOpen,
                          onChanged: (v) async {
                            try {
                              await context.read<SpaceProvider>().updateSpace(
                                    space.id,
                                    {'isOpen': v},
                                  );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                        ),
                        IconButton(
                          onPressed: () =>
                              context.go('/admin/spaces/${space.id}'),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () async {
                            try {
                              await context
                                  .read<SpaceProvider>()
                                  .deleteSpace(space.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Deleted')),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class AddEditSpaceScreen extends StatefulWidget {
  final String? spaceId;
  const AddEditSpaceScreen({super.key, required this.spaceId});

  @override
  State<AddEditSpaceScreen> createState() => _AddEditSpaceScreenState();
}

class _AddEditSpaceScreenState extends State<AddEditSpaceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imgCtrl = TextEditingController();
  final _maxCapCtrl = TextEditingController(text: '10');
  final _openTimeCtrl = TextEditingController(text: '06:00');
  final _closeTimeCtrl = TextEditingController(text: '22:00');
  final _floorCtrl = TextEditingController(text: '0');
  final _rulesCtrl = TextEditingController(text: 'Rule 1, Rule 2');
  final _amenitiesCtrl = TextEditingController(text: 'Amenity 1, Amenity 2');
  final _slotMinutesCtrl = TextEditingController(text: '30');

  bool _isOpen = true;
  bool _bookingRequired = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.spaceId == null) return;
      final spaceList = context
          .read<SpaceProvider>()
          .spaces
          .where((s) => s.id == widget.spaceId)
          .toList();
      final space = spaceList.isEmpty ? null : spaceList.first;
      if (space == null) return;

      _nameCtrl.text = space.name;
      _typeCtrl.text = space.type;
      _descCtrl.text = space.description;
      _imgCtrl.text = space.imageUrl;
      _maxCapCtrl.text = space.maxCapacity.toString();
      _isOpen = space.isOpen;
      _openTimeCtrl.text = space.openTime;
      _closeTimeCtrl.text = space.closeTime;
      _floorCtrl.text = space.floorNumber.toString();
      _rulesCtrl.text = space.rules.join(', ');
      _amenitiesCtrl.text = space.amenities.join(', ');
      _bookingRequired = space.bookingRequired;
      _slotMinutesCtrl.text = space.slotDurationMinutes.toString();

      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _descCtrl.dispose();
    _imgCtrl.dispose();
    _maxCapCtrl.dispose();
    _openTimeCtrl.dispose();
    _closeTimeCtrl.dispose();
    _floorCtrl.dispose();
    _rulesCtrl.dispose();
    _amenitiesCtrl.dispose();
    _slotMinutesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final spaceProvider = context.read<SpaceProvider>();

    setState(() => _busy = true);
    try {
      final spaceData = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'type': _typeCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'imageUrl': _imgCtrl.text.trim(),
        'maxCapacity': int.parse(_maxCapCtrl.text.trim()),
        'isOpen': _isOpen,
        'openTime': _openTimeCtrl.text.trim(),
        'closeTime': _closeTimeCtrl.text.trim(),
        'floorNumber': int.parse(_floorCtrl.text.trim()),
        'rules': _rulesCtrl.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'amenities': _amenitiesCtrl.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'bookingRequired': _bookingRequired,
        'slotDurationMinutes': int.parse(_slotMinutesCtrl.text.trim()),
      };

      if (widget.spaceId == null) {
        final model = SpaceModel(
          id: '',
          name: spaceData['name'],
          type: spaceData['type'],
          description: spaceData['description'],
          imageUrl: spaceData['imageUrl'],
          maxCapacity: spaceData['maxCapacity'],
          currentOccupancy: 0,
          isOpen: _isOpen,
          openTime: spaceData['openTime'],
          closeTime: spaceData['closeTime'],
          floorNumber: spaceData['floorNumber'],
          rules: (spaceData['rules'] as List<String>),
          amenities: (spaceData['amenities'] as List<String>),
          bookingRequired: _bookingRequired,
          slotDurationMinutes: spaceData['slotDurationMinutes'],
          createdAt: Timestamp.now(),
        );
        await spaceProvider.addSpace(model);
        if (!context.mounted) return;
        context.go('/admin/spaces');
      } else {
        await spaceProvider.updateSpace(widget.spaceId!, spaceData);
        if (!context.mounted) return;
        context.go('/admin/spaces');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.spaceId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Space' : 'Add Space'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => ValidatorsEx.required(v, fieldName: 'Name'),
              ),
              TextFormField(
                controller: _typeCtrl,
                decoration: const InputDecoration(labelText: 'Type (gym/hall/parking/pool/clubhouse)'),
                validator: (v) =>
                    ValidatorsEx.required(v, fieldName: 'Type'),
              ),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextFormField(
                controller: _imgCtrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _maxCapCtrl,
                      decoration: const InputDecoration(labelText: 'Max Capacity'),
                      keyboardType: TextInputType.number,
                      validator: (v) => ValidatorsEx.required(v, fieldName: 'Max Capacity'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _slotMinutesCtrl,
                      decoration: const InputDecoration(labelText: 'Slot Minutes (30/60)'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _openTimeCtrl,
                      decoration: const InputDecoration(labelText: 'Open Time (HH:mm)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _closeTimeCtrl,
                      decoration: const InputDecoration(labelText: 'Close Time (HH:mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _floorCtrl,
                decoration: const InputDecoration(labelText: 'Floor Number'),
                keyboardType: TextInputType.number,
              ),
              SwitchListTile(
                value: _isOpen,
                onChanged: (v) => setState(() => _isOpen = v),
                title: const Text('Open'),
              ),
              SwitchListTile(
                value: _bookingRequired,
                onChanged: (v) => setState(() => _bookingRequired = v),
                title: const Text('Booking required'),
              ),
              TextFormField(
                controller: _rulesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Rules (comma separated)',
                ),
              ),
              TextFormField(
                controller: _amenitiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Amenities (comma separated)',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(),
                        )
                      : Text(isEdit ? 'Save Changes' : 'Create Space'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

