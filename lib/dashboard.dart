import 'dart:convert';
import 'dart:math' as math;

import 'package:bloc_imp/apps_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_drawer.dart';
import 'app_text.dart';
import 'login/model/login_response_model.dart';
import 'network/api_constants.dart';
import 'storage/user_storage.dart';
import 'dashboard/bloc/dashboard_bloc.dart';
import 'dashboard/bloc/dashboard_event.dart';
import 'dashboard/bloc/dashboard_state.dart';
import 'dashboard/repository/dashboard_repository.dart';

// ---- Colors (change these to match your design) ----
const Color _kBlue = Color(0xFF3B87D0); // selected tab + center button
const Color _kItemBg = Color(0xFFEFEFEF); // unselected tab background

/// Helper method to construct [ImageProvider] from saved user profile setting.
ImageProvider getProfileImageProvider(LoginResponse? user) {
  String? imagePath;
  if (user?.publicUserSettings != null) {
    for (final setting in user!.publicUserSettings!) {
      if (setting.key?.toLowerCase() == 'image' &&
          setting.value != null &&
          setting.value!.isNotEmpty) {
        imagePath = setting.value;
        break;
      }
    }
  }

  if (imagePath == null || imagePath.trim().isEmpty) {
    return const AssetImage('assets/images/user_profile.png');
  }

  if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
    return NetworkImage(imagePath);
  }

  if (imagePath.startsWith('/')) {
    return NetworkImage('${ApiConstants.imageBaseUrl}$imagePath');
  }

  if (imagePath.startsWith('assets/')) {
    return AssetImage(imagePath);
  }

  try {
    final cleanBase64 = imagePath.contains(',')
        ? imagePath.split(',').last
        : imagePath;
    final bytes = base64Decode(cleanBase64);
    return MemoryImage(bytes);
  } catch (_) {
    return const AssetImage('assets/images/user_profile.png');
  }
}

// =====================================================================
// DASHBOARD SCREEN
// =====================================================================
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc(repository: DashboardRepository()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  void _fetchDashboardData() async {
    final user = await UserStorage.instance.getUser();
    final userId = user?.id ?? "0";
    if (mounted) {
      context.read<DashboardBloc>().add(
        FetchDashboardDataEvent(userId: userId, lat: 59.9139, lng: 10.7522),
      );
    }
  }

  // One page per tab. Method recreates pages dynamically based on state
  List<Widget> _buildPages(DashboardState state) {
    return [
      ListView(
        padding: EdgeInsets.zero,
        children: [
          const _DashboardHeader(),
          const SizedBox(height: 20),
          const _UserProfileCard(),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 3, // 60%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(child: AppText.heading('Ride Stats')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2, // 40%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(child: AppText.heading('Earnings')),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 1, // 50%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(child: AppText.label('Purchase')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1, // 50%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(
                        child: AppText.label(
                          state.isActiveMember
                              ? 'Premium\nMember'
                              : 'Upgrade\nMembership',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1, // 50%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(child: AppText.label('Rides')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1, // 50%
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 100,
                      child: Center(child: AppText.label('Safety Info')),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: SizedBox(
                width: double.infinity,
                height: 100,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: AppText.heading(
                            "Friends",
                            color: AppColors.textColor,
                          ),
                        ),
                        Row(
                          children: [
                            AppText.subHeading(
                              "See All",
                              color: AppColors.primary,
                            ),
                            Icon(Icons.arrow_right, color: AppColors.primary),
                          ],
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 48,
                            height: 48,
                            child: Image(
                              image: AssetImage(
                                'assets/images/plus_dotted.png',
                              ),
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width:
                                48 +
                                32 * 2, // diameter + offset * (count - 1) = 112
                            height: 48,
                            child: Stack(
                              children: List.generate(3, (i) {
                                return Positioned(
                                  left: i * 32.0, // smaller than 48 = overlap
                                  child: Container(
                                    padding: const EdgeInsets.all(
                                      2,
                                    ), // white ring between avatars
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const CircleAvatar(
                                      radius: 22,
                                      backgroundImage: AssetImage(
                                        'assets/images/user_profile.png',
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppText.subHeading(
                            "- ${state.friendCount} Friends${state.pendingFriendRequests > 0 ? ' (${state.pendingFriendRequests} pending)' : ''}",
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: SizedBox(
                width: double.infinity,
                height: 120,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    AppText.heading(
                      "Recent Activity",
                      color: AppColors.textColor,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 48,
                              height: 48,
                              child: Image(
                                image: AssetImage(
                                  'assets/images/user_profile.png',
                                ),
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText.subHeading(
                                  "John Doe",
                                  color: AppColors.textColor,
                                ),
                                AppText.label(
                                  "Completed a ride",
                                  color: AppColors.subTextColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      const Center(child: Text('Trails')),
      const Center(child: Text('Activity')),
      const Center(child: Text('Calendar')),
    ];
  }

  void _onStartRide() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Start Ride tapped')));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final pages = _buildPages(state);

        return Scaffold(
          extendBodyBehindAppBar: true,
          drawer: const AppDrawer(), // the side navigation bar
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.all(6.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.menu, color: Colors.black87),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications,
                          color: Colors.black87,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Notifications tapped'),
                            ),
                          );
                        },
                      ),
                      if (state.unreadCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${state.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: state.isLoadingSync
              ? const Center(child: CircularProgressIndicator())
              : pages[_currentIndex],
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            onCenterTap: _onStartRide,
          ),
        );
      },
    );
  }
}

// =====================================================================
// USER PROFILE CARD (Loads user profile & displays saved avatar)
// =====================================================================
class _UserProfileCard extends StatefulWidget {
  const _UserProfileCard();

  @override
  State<_UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<_UserProfileCard> {
  LoginResponse? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await UserStorage.instance.getUser();
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nameFromFirstLast =
        '${_user?.firstName ?? ''} ${_user?.lastName ?? ''}'.trim();
    final displayName =
        (_user?.fullName != null && _user!.fullName!.trim().isNotEmpty)
        ? _user!.fullName!
        : nameFromFirstLast.isNotEmpty
        ? nameFromFirstLast
        : (_user?.username.isNotEmpty == true)
        ? _user!.username
        : (_user?.email.isNotEmpty == true)
        ? _user!.email
        : 'John Doe';

    final role = (_user?.roleName != null && _user!.roleName!.isNotEmpty)
        ? _user!.roleName!
        : 'Basic';

    return Center(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: getProfileImageProvider(_user),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.heading(displayName),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.lightBlue.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: AppText.subHeading(
                            role,
                            color: Colors.lightBlue.shade800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppText.subHeading(
                          'Date',
                          color: AppColors.subTextColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// DASHBOARD HEADER (Image + Bottom-aligned User Name & Profile Avatar)
// =====================================================================
class _DashboardHeader extends StatefulWidget {
  const _DashboardHeader();

  @override
  State<_DashboardHeader> createState() => _DashboardHeaderState();
}

class _DashboardHeaderState extends State<_DashboardHeader> {
  String _userName = 'User';
  String _infoLabel = 'Active Rider';
  LoginResponse? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await UserStorage.instance.getUser();
    if (user != null && mounted) {
      final nameFromFirstLast = '${user.firstName} ${user.lastName}'.trim();
      setState(() {
        _user = user;
        _userName = (user.fullName != null && user.fullName!.trim().isNotEmpty)
            ? user.fullName!
            : nameFromFirstLast.isNotEmpty
            ? nameFromFirstLast
            : user.username.isNotEmpty
            ? user.username
            : user.email;
        _infoLabel = (user.roleName != null && user.roleName!.isNotEmpty)
            ? user.roleName!
            : 'Active Rider';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: AssetImage('assets/images/dashboard.jpg'),
            fit: BoxFit.cover,
          ),
          // Gradient overlay at the bottom for text readability
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.65),
                ],
                stops: const [0.4, 1.0],
              ),
            ),
          ),
          // Bottom-aligned User Name and profile avatar
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText.heading(_userName, color: Colors.white),
                    const SizedBox(height: 4),
                    AppText.label(_infoLabel, color: Colors.white70),
                  ],
                ),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  backgroundImage: getProfileImageProvider(_user),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// CUSTOM BOTTOM NAV BAR
// =====================================================================
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCenterTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onCenterTap,
  });

  static const List<IconData> _icons = [
    Icons.dashboard_rounded, // tab 0
    Icons.landscape_rounded, // tab 1
    Icons.menu_rounded, // tab 2
    Icons.event_available_rounded, // tab 3
  ];

  static const double _barHeight = 72; // the white bar
  static const double _overhang = 36; // how far the center button sticks out

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: _barHeight + _overhang + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight + bottomInset,
            child: Container(
              padding: EdgeInsets.only(bottom: bottomInset),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(child: _navItem(0)),
                  Expanded(child: _navItem(1)),
                  const SizedBox(width: 110), // empty space for center button
                  Expanded(child: _navItem(2)),
                  Expanded(child: _navItem(3)),
                ],
              ),
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: _StartRideButton(onTap: onCenterTap)),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index) {
    return _NavItem(
      icon: _icons[index],
      selected: currentIndex == index,
      onTap: () => onTap(index),
    );
  }
}

// =====================================================================
// ONE TAB (rounded square)
// =====================================================================
class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 60,
          height: 50,
          decoration: BoxDecoration(
            color: selected ? _kBlue : _kItemBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 28, color: selected ? Colors.white : _kBlue),
        ),
      ),
    );
  }
}

// =====================================================================
// CENTER BUTTON (blue circle + dotted ring)
// =====================================================================
class _StartRideButton extends StatelessWidget {
  final VoidCallback onTap;
  const _StartRideButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 96,
        height: 96,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            CustomPaint(
              size: const Size(96, 96),
              painter: _DashedCirclePainter(
                color: _kBlue.withValues(alpha: 0.6),
              ),
            ),
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: _kBlue,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/ic_skotersverige_logo_white.png',
                    width: 44,
                    height: 22,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  ),
                  const Text(
                    'Start\nRide',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Draws a circle made of small dashes
class _DashedCirclePainter extends CustomPainter {
  final Color color;
  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    const dashCount = 40;
    const sweep = 2 * math.pi / dashCount;

    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.5,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter old) => old.color != color;
}
