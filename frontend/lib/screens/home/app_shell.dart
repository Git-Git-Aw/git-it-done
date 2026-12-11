import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_services.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/form_dialog.dart';
import '../../widgets/avatar_store.dart';
import '../../widgets/user_avatar.dart';
import '../chat/chat_screens.dart';
import '../landlord/dorm_info_page.dart';
import '../landlord/inquiries_page.dart';
import '../landlord/landlord_maintenance_page.dart';
import '../landlord/landlord_payments_page.dart';
import '../landlord/reports_page.dart';
import '../landlord/rooms_page.dart';
import '../landlord/tenants_page.dart';
import '../maintenance/tenant_maintenance_page.dart';
import '../payments/tenant_payments_page.dart';
import 'announcements_page.dart';
import 'landlord_dashboard_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';
import 'tenant_dashboard_page.dart';

/// One tab of the signed-in app.
class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
    this.showsUnread = false,
    this.hidden = false,
    this.topBar = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function() builder;

  /// True for a page that is not in the menu (My profile is opened from the
  /// account menu instead).
  final bool hidden;

  /// True for a page that sits in the top bar on phones (next to the account
  /// picture) instead of the bottom bar. The side menu on wide screens still
  /// lists it.
  final bool topBar;

  /// True for the Notifications tab: it shows the unread badge.
  final bool showsUnread;
}

/// The frame around every signed-in page: a dark side menu on wide screens
/// (web and desktop) and a floating bar on phones. On a phone with many tabs,
/// the first four stay in the bar and the rest are under "More".
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.user});

  final AppUser user;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  /// Goes up on every tab tap, so the page is rebuilt and loads fresh data.
  int _visit = 0;

  late final List<_NavItem> _items = _buildItems();

  /// The pages shown in the menu. Hidden pages (My profile) are always last.
  int get _visibleCount => _items.where((item) => !item.hidden).length;
  /// The pages in the phone bottom bar and its More sheet, in order. The pages
  /// in the top bar (Announcements, Notifications) and My profile are not here.
  late final List<int> _phoneOrder = [
    for (var i = 0; i < _items.length; i++)
      if (!_items[i].hidden && !_items[i].topBar) i,
  ];
  bool get _hasMore => _phoneOrder.length > 5;
  int get _primaryCount => _hasMore ? 4 : _phoneOrder.length;

  List<_NavItem> _buildItems() {
    final user = widget.user;
    final dashboard = _NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      builder: () => user.isLandlord
          ? const LandlordDashboardPage()
          : TenantDashboardPage(user: user),
    );
    final aiManager = _NavItem(
      label: 'AI Manager',
      icon: Icons.smart_toy_outlined,
      selectedIcon: Icons.smart_toy,
      builder: () => ChatPage(user: user),
    );
    final announcements = _NavItem(
      label: 'Announcements',
      icon: Icons.campaign_outlined,
      selectedIcon: Icons.campaign,
      topBar: true,
      builder: () => AnnouncementsPage(user: user),
    );
    final notifications = _NavItem(
      label: 'Notifications',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications,
      showsUnread: true,
      topBar: true,
      builder: () => const NotificationsPage(),
    );
    final profile = _NavItem(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      hidden: true,
      builder: () => ProfilePage(user: user),
    );

    if (user.isLandlord) {
      return [
        dashboard,
        _NavItem(
          label: 'Payments',
          icon: Icons.payments_outlined,
          selectedIcon: Icons.payments,
          builder: () => const LandlordPaymentsPage(),
        ),
        _NavItem(
          label: 'Maintenance',
          icon: Icons.build_outlined,
          selectedIcon: Icons.build,
          builder: () => const LandlordMaintenancePage(),
        ),
        aiManager,
        _NavItem(
          label: 'Rooms',
          icon: Icons.meeting_room_outlined,
          selectedIcon: Icons.meeting_room,
          builder: () => const RoomsPage(),
        ),
        _NavItem(
          label: 'Tenants',
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          builder: () => const TenantsPage(),
        ),
        announcements,
        _NavItem(
          label: 'Inquiries',
          icon: Icons.question_answer_outlined,
          selectedIcon: Icons.question_answer,
          builder: () => const InquiriesPage(),
        ),
        _NavItem(
          label: 'Reports',
          icon: Icons.assessment_outlined,
          selectedIcon: Icons.assessment,
          builder: () => const ReportsPage(),
        ),
        _NavItem(
          label: 'Dorm info',
          icon: Icons.apartment_outlined,
          selectedIcon: Icons.apartment,
          builder: () => const DormInfoPage(),
        ),
        notifications,
        profile,
      ];
    }
    return [
      dashboard,
      _NavItem(
        label: 'Payments',
        icon: Icons.payments_outlined,
        selectedIcon: Icons.payments,
        builder: () => const TenantPaymentsPage(),
      ),
      _NavItem(
        label: 'Maintenance',
        icon: Icons.build_outlined,
        selectedIcon: Icons.build,
        builder: () => const TenantMaintenancePage(),
      ),
      aiManager,
      announcements,
      notifications,
      profile,
    ];
  }

  @override
  void initState() {
    super.initState();
    AppServices.refreshUnread();
    // Shows the picture this person picked in My profile.
    AvatarStore.load(widget.user.id);
    // Quietly refreshes the copy saved on this device.
    AppServices.backgroundSync(widget.user);
  }

  void _select(int index) {
    // A tiny tap on phones that can vibrate. It does nothing on the web.
    HapticFeedback.selectionClick();
    setState(() {
      _index = index;
      _visit++;
    });
    // The Notifications page updates the badge by itself.
    if (!_items[index].showsUnread) {
      AppServices.refreshUnread();
    }
  }

  Future<void> _openMore() async {
    final chosen = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text('More', style: dialogTitleStyle),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.5,
                children: [
                  for (var p = _primaryCount; p < _phoneOrder.length; p++)
                    _MoreTile(
                      label: _items[_phoneOrder[p]].label,
                      icon: Icon(
                        _phoneOrder[p] == _index
                            ? _items[_phoneOrder[p]].selectedIcon
                            : _items[_phoneOrder[p]].icon,
                      ),
                      selected: _phoneOrder[p] == _index,
                      onTap: () => Navigator.of(sheetContext).pop(_phoneOrder[p]),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && mounted) _select(chosen);
  }

  Widget _iconFor(_NavItem item, {required bool selected}) {
    final icon = Icon(selected ? item.selectedIcon : item.icon);
    if (!item.showsUnread) return icon;
    return ValueListenableBuilder<int>(
      valueListenable: AppServices.unreadCount,
      builder: (context, count, _) => Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: icon,
      ),
    );
  }

  /// Shown above the page while saved data is displayed because the server
  /// cannot be reached.
  Widget _offlineBanner() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: AppServices.api.offlineSince,
      builder: (context, since, _) {
        if (since == null) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4D6),
            borderRadius: BorderRadius.circular(radiusM),
            border: Border.all(color: lampAmber.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_off, size: 20, color: Colors.orange.shade900),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You are offline. Showing data saved on this device '
                  '(last updated ${formatDateTime(since.toIso8601String())}).',
                  style: TextStyle(color: Colors.orange.shade900),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _visit++),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );
  }

  /// A round icon button in the top bar (Announcements, Notifications). The
  /// page that is open gets a soft brown circle behind its icon.
  /// The logo and name work as a button back to a fresh Dashboard.
  Widget _homeLink(Widget child) {
    return SelectionContainer.disabled(
      child: Tooltip(
        message: 'Go to Dashboard',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _select(0),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _topBarButton(int index) {
    final item = _items[index];
    final selected = _index == index;
    return IconButton(
      tooltip: item.label,
      onPressed: () => _select(index),
      style: IconButton.styleFrom(
        foregroundColor: brandDeep,
        backgroundColor:
            selected ? brandDeep.withValues(alpha: 0.10) : Colors.transparent,
      ),
      icon: _iconFor(item, selected: selected),
    );
  }

  /// The top bar on phones: logo, then Announcements, Notifications and the
  /// account picture. (On wide screens the side menu holds all of these.)
  PreferredSizeWidget _buildAppBar() {
    final topBarPages = [
      for (var i = 0; i < _items.length; i++)
        if (_items[i].topBar) i,
    ];
    return AppBar(
      foregroundColor: brandDeep,
      backgroundColor: pageBackground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleSpacing: 12,
      shape: const Border(bottom: BorderSide(color: lineSoft)),
      title: _homeLink(const Row(
        children: [
          LogoTile(size: 36),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Git-Inside',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      )),
      actions: [
        for (final index in topBarPages) _topBarButton(index),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 12),
          child: _accountMenu(
            position: PopupMenuPosition.under,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: brandDeep.withValues(alpha: 0.18)),
              ),
              child: UserAvatar(user: widget.user, size: 32),
            ),
          ),
        ),
      ],
    );
  }

  /// Asks first, then logs out (the same question the profile page asks).
  Future<void> _logout() async {
    final sure = await confirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to log in again to use Git-Inside.',
      confirmLabel: 'Log out',
    );
    if (sure) await AppServices.auth.logout();
  }

  /// The account menu: a card with who is signed in, then My profile, then
  /// Log out (in red, below a line, so it is not pressed by mistake).
  Widget _accountMenu({
    required Widget child,
    required PopupMenuPosition position,
  }) {
    final user = widget.user;
    final role = user.isLandlord ? 'Landlord' : 'Tenant';
    return PopupMenuButton<String>(
      tooltip: 'Account',
      position: position,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: brandDeep.withValues(alpha: 0.35),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 320),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
        side: const BorderSide(color: lineSoft),
      ),
      onSelected: (value) {
        if (value == 'profile') _select(_items.length - 1);
        if (value == 'logout') _logout();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          height: 0,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                UserAvatar(user: user, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: inkDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: inkSoft, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: brandDeep.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          role,
                          style: const TextStyle(
                            color: brandDeep,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const PopupMenuDivider(height: 1),
        const PopupMenuItem<String>(
          value: 'profile',
          height: 48,
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20, color: brandDeep),
              SizedBox(width: 12),
              Text('My profile', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'logout',
          height: 48,
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Text(
                'Log out',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      child: child,
    );
  }

  /// The signed in person at the bottom of the side menu. Clicking it opens
  /// the account menu.
  Widget _buildAccountCard(bool extended) {
    final user = widget.user;
    final role = user.isLandlord ? 'Landlord' : 'Tenant';
    if (!extended) {
      return _accountMenu(
        position: PopupMenuPosition.over,
        child: UserAvatar(user: user, size: 40, onDark: true),
      );
    }
    return _accountMenu(
      position: PopupMenuPosition.over,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            UserAvatar(user: user, size: 36, onDark: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    role,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.unfold_more, color: Colors.white54, size: 20),
          ],
        ),
      ),
    );
  }

  /// The dark side menu for wide screens. It shows the logo on top, the pages
  /// in the middle (it scrolls when the window is short), and the signed-in
  /// person at the bottom.
  Widget _buildSidebar(bool extended) {
    return Container(
      width: extended ? 264 : 92,
      decoration: const BoxDecoration(gradient: nightGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(extended ? 20 : 0, 18, extended ? 20 : 0, 12),
            child: _homeLink(Row(
              mainAxisAlignment:
                  extended ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                const LogoTile(size: 38),
                if (extended) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Git-Inside',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ],
              ],
            )),
          ),
          Expanded(
            // The items share the free height, so all of them fit on a normal
            // window. Only a very short window has to scroll.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fit = constraints.maxHeight / _visibleCount - 2;
                final itemHeight = fit.clamp(36.0, 46.0).toDouble();
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: extended ? 12 : 10),
                  children: [
                    for (var i = 0; i < _visibleCount; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: _SideItem(
                          label: _items[i].label,
                          icon: _iconFor(_items[i], selected: i == _index),
                          selected: i == _index,
                          extended: extended,
                          height: itemHeight,
                          onTap: () => _select(i),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(extended ? 12 : 10, 8, extended ? 12 : 10, 12),
            child: _buildAccountCard(extended),
          ),
        ],
      ),
        ],
      ),
    );
  }

  /// The bar at the bottom of a phone: a floating rounded brown pill. The
  /// first four pages are in it, and the rest are under More. The page that is
  /// open lights up like a window. A page from the top bar leaves all tabs off.
  Widget _buildPhoneBar() {
    final moreSelected =
        _hasMore && _phoneOrder.indexOf(_index) >= _primaryCount;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: brandGradient,
            borderRadius: BorderRadius.circular(32),
            boxShadow: softShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: [
                for (var p = 0; p < _primaryCount; p++)
                  Expanded(
                    child: _BarItem(
                      label: _items[_phoneOrder[p]].label,
                      icon: Icon(
                        _phoneOrder[p] == _index
                            ? _items[_phoneOrder[p]].selectedIcon
                            : _items[_phoneOrder[p]].icon,
                      ),
                      selected: _phoneOrder[p] == _index,
                      onTap: () => _select(_phoneOrder[p]),
                    ),
                  ),
                if (_hasMore)
                  Expanded(
                    child: _BarItem(
                      label: 'More',
                      icon: const Icon(Icons.apps_rounded),
                      selected: moreSelected,
                      onTap: _openMore,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 800;
    final extended = width >= 1100;

    // The page fades and slides in a little when the tab changes.
    final switcher = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey<String>('page-$_index-$_visit'),
        child: _items[_index].builder(),
      ),
    );

    // A soft golden glow in the top right corner gives the pages some depth.
    final page = SelectionArea(
      child: Title(
        title: '${_items[_index].label} | Git-Inside',
        color: brandDeep,
        child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(1.0, -1.1),
          radius: 1.3,
          colors: [
            lampAmber.withValues(alpha: 0.16),
            lampAmber.withValues(alpha: 0),
          ],
        ),
      ),
      child: switcher,
        ),
      ),
    );

    if (!wide) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Column(
          children: [
            _offlineBanner(),
            Expanded(child: page),
          ],
        ),
        bottomNavigationBar: _buildPhoneBar(),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(extended),
          Expanded(
            child: Column(
              children: [
                _offlineBanner(),
                Expanded(child: page),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One page in the dark side menu. The mouse over it gives a soft light, the
/// chosen page gets a lit pill with a yellow bar that grows in.
class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.extended,
    required this.height,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final bool extended;

  /// Height of the item. The text gets a little smaller when it is under 42.
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.white.withValues(alpha: 0.72);
    final item = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        hoverColor: Colors.white.withValues(alpha: 0.08),
        splashColor: Colors.white.withValues(alpha: 0.12),
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: AnimatedContainer(
          duration: motionMedium,
          curve: motionCurve,
          height: height,
          padding: EdgeInsets.symmetric(horizontal: extended ? 12 : 0),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment:
                extended ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              if (extended)
                AnimatedContainer(
                  duration: motionMedium,
                  curve: motionCurve,
                  width: 4,
                  height: selected ? 22 : 0,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: lampAmber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              IconTheme(
                data: IconThemeData(
                  color: selected ? lampAmber : fg,
                  size: 22,
                ),
                child: icon,
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: height < 42 ? 13.5 : 14.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return extended ? item : Tooltip(message: label, child: item);
  }
}

/// One tab of the phone bottom bar: an icon with a label under it. The open
/// tab gets a gold glow behind its icon, a gold icon and a white label.
class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        hoverColor: Colors.white.withValues(alpha: 0.08),
        splashColor: Colors.white.withValues(alpha: 0.12),
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: motionMedium,
                curve: motionCurve,
                width: 54,
                height: 30,
                decoration: BoxDecoration(
                  color: selected
                      ? lampAmber.withValues(alpha: 0.22)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: selected ? lampAmber : Colors.white70,
                      size: 22,
                    ),
                    child: icon,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One page in the "More" sheet on phones: a white card with the page icon in
/// a soft brown square.
class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? brandDeep.withValues(alpha: 0.08) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
        side: BorderSide(color: selected ? brandPurple : lineSoft),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radiusM),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: brandDeep.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconTheme(
                  data: const IconThemeData(color: brandDeep, size: 22),
                  child: icon,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: inkDark,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
