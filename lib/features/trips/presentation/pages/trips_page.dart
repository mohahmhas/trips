// lib/features/trips/presentation/pages/trips_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hive/hive.dart';
import 'package:mohamed_hassan_trips/core/services/hive_service.dart';
import 'package:mohamed_hassan_trips/features/trips/presentation/viewmodels/trips_viewmodel.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/styles.dart';
import '../../../../generated/assets.dart';
import '../providers/trips_providers.dart';
import '../widgets/custom_appbar.dart';
import '../widgets/trip_card.dart';

class TripsPage extends ConsumerStatefulWidget {
  const TripsPage({super.key});

  @override
  ConsumerState<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends ConsumerState<TripsPage> {
  String? userName;
  String? userImage;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Load trips when the page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tripsViewModelProvider.notifier).loadTrips();
    });
  }

  Future<void> _loadUserData() async {
    try {
      var box = await Hive.openBox('userBox');
      if (mounted) {
        setState(() {
          userName = box.get('name', defaultValue: 'Guest');
          userImage = box.get('image',
              defaultValue: 'https://ui-avatars.com/api/?name=Guest');
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        setState(() {
          userName = 'Guest';
          userImage = 'https://ui-avatars.com/api/?name=Guest';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripsState = ref.watch(filteredTripsProvider);

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        userName: userName ?? 'Loading...',
        userImage: userImage ?? 'https://ui-avatars.com/api/?name=User',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        onSettingsPressed: () {},
        onNotificationsPressed: () {},
      ),
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          // Desktop/Tablet Header with Filter and Add Button
          if (kIsWeb || ResponsiveBreakpoints.of(context).largerThan(TABLET))
            _buildDesktopHeader(context),

          // Main Content
          Expanded(
            child: tripsState.when(
              initial: () => _buildEmptyState(),
              loading: () => _buildLoadingState(),
              loaded: (trips) => _buildLoadedState(trips),
              error: (message) => _buildErrorState(message),
            ),
          ),
        ],
      ),
      // Mobile FAB for adding trips
      floatingActionButton: ResponsiveBreakpoints.of(context).isMobile
          ? FloatingActionButton.extended(
        onPressed: () => context.pussNamed(Routes.addTripScreen),
        icon: const Icon(Icons.add),
        label: const Text('Add Trip'),
        backgroundColor: ColorsManager.mainButton,
      )
          : null,
    );
  }

  Widget _buildDesktopHeader(BuildContext context) {
    final currentFilter = ref.watch(tripStatusFilterProvider);

    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 32),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Items", style: TextStyles.font32Bold(context)),
          Row(
            children: [
              // Filter Button with Popup Menu
              PopupMenuButton<String?>(
                initialValue: currentFilter,
                onSelected: (value) {
                  ref.read(tripStatusFilterProvider.notifier).state = value;
                },
                tooltip: 'Filter trips',
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentFilter != null && currentFilter != 'All'
                        ? ColorsManager.mainButton.withOpacity(0.1)
                        : ColorsManager.cardBackground,
                    border: currentFilter != null && currentFilter != 'All'
                        ? Border.all(color: ColorsManager.mainButton, width: 2)
                        : null,
                  ),
                  child: SvgPicture.asset(
                    Assets.imagesFilter,
                    width: 18,
                    height: 18,
                    fit: BoxFit.scaleDown,
                    colorFilter: currentFilter != null && currentFilter != 'All'
                        ? const ColorFilter.mode(
                      ColorsManager.mainButton,
                      BlendMode.srcIn,
                    )
                        : null,
                  ),
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: null,
                    child: Row(
                      children: [
                        Icon(
                          currentFilter == null
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        const Text('All Trips'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'Proposal Sent',
                    child: Row(
                      children: [
                        Icon(
                          currentFilter == 'Proposal Sent'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        const Text('Proposal Sent'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Pending Approval',
                    child: Row(
                      children: [
                        Icon(
                          currentFilter == 'Pending Approval'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        const Text('Pending Approval'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Ready for travel',
                    child: Row(
                      children: [
                        Icon(
                          currentFilter == 'Ready for travel'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 12),
                        const Text('Ready for travel'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              SizedBox(
                height: 48,
                child: const VerticalDivider(
                  color: ColorsManager.divider,
                  thickness: 1,
                ),
              ),
              const SizedBox(width: 14),
              // Add New Item Button
              InkWell(
                onTap: () => context.pussNamed(Routes.addTripScreen),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 177,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ColorsManager.mainButton,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add, color: ColorsManager.white),
                      const SizedBox(width: 8),
                      Text(
                        "Add a New Item",
                        style: TextStyles.font14Regular(context).copyWith(
                          color: ColorsManager.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: ColorsManager.mainButton,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(
                    userImage ?? 'https://ui-avatars.com/api/?name=User',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  userName ?? 'Guest',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.travel_explore),
            title: const Text('My Trips'),
            selected: true,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              context.pussNamed(Routes.settingsScreen);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              HiveService.logout();
              context.pushReplacementNamed(Routes.loginScreen);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading trips...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(tripsViewModelProvider.notifier).loadTrips();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final currentFilter = ref.watch(tripStatusFilterProvider);
    final hasFilter = currentFilter != null && currentFilter != 'All';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilter ? Icons.filter_list_off : Icons.travel_explore,
            size: 64,
            color: AppTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilter ? 'No trips found' : 'No trips yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilter
                ? 'Try changing the filter'
                : 'Your trips will appear here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          if (hasFilter) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                ref.read(tripStatusFilterProvider.notifier).state = null;
              },
              icon: const Icon(Icons.clear),
              label: const Text('Clear Filter'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadedState(trips) {
    if (trips.isEmpty) {
      return _buildEmptyState();
    }

    // Use ResponsiveBreakpoints to determine layout
    if (ResponsiveBreakpoints.of(context).isMobile) {
      return _buildMobileLayout(trips);
    } else {
      return _buildDesktopLayout(trips);
    }
  }

  Widget _buildMobileLayout(trips) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SizedBox(
            height: 320,
            child: TripCard(trip: trips[index]),
          ),
        );
      },
    );
  }

  Widget _buildDesktopLayout(trips) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ResponsiveGridView.builder(
        gridDelegate: ResponsiveGridDelegate(
          crossAxisExtent: 400,
          mainAxisSpacing: ResponsiveValue<double>(
            context,
            conditionalValues: [
              const Condition.equals(name: MOBILE, value: 16.0),
              const Condition.equals(name: TABLET, value: 20.0),
              const Condition.equals(name: DESKTOP, value: 24.0),
            ],
            defaultValue: 24.0,
          ).value,
          crossAxisSpacing: ResponsiveValue<double>(
            context,
            conditionalValues: [
              const Condition.equals(name: MOBILE, value: 16.0),
              const Condition.equals(name: TABLET, value: 20.0),
              const Condition.equals(name: DESKTOP, value: 24.0),
            ],
            defaultValue: 24.0,
          ).value,
          childAspectRatio: 243.25 / 190,
        ),
        itemCount: trips.length,
        itemBuilder: (context, index) {
          return TripCard(trip: trips[index]);
        },
      ),
    );
  }
}