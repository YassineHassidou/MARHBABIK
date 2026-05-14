import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/providers/auth_provider.dart';
import 'package:marhababik360/providers/service_provider.dart';
import 'package:marhababik360/widgets/custom_button.dart';
import 'package:marhababik360/screens/worker/add_service_screen.dart';
import 'package:marhababik360/screens/worker/worker_services_screen.dart';
import 'package:marhababik360/screens/worker/worker_profile_screen.dart';

class WorkerDashboardScreen extends StatefulWidget {
  const WorkerDashboardScreen({super.key});

  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const _DashboardPage(),
    const WorkerServicesScreen(),
    const WorkerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Theme.of(context).colorScheme.surface,
          indicatorColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant),
              selectedIcon: Icon(Icons.dashboard, color: Theme.of(context).colorScheme.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outline, color: Theme.of(context).colorScheme.onSurfaceVariant),
              selectedIcon: Icon(Icons.work, color: Theme.of(context).colorScheme.primary),
              label: 'Services',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Theme.of(context).colorScheme.onSurfaceVariant),
              selectedIcon: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final serviceProvider = context.watch<ServiceProvider>();
    final user = authProvider.currentUser;
    final myServices = serviceProvider.getServicesByWorkerId(user?.id ?? '');

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: context.textStyles.titleLarge?.bold),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: AppSpacing.paddingLg,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.waving_hand, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Welcome back!',
                        style: context.textStyles.titleLarge?.semiBold.withColor(Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user?.fullName ?? 'Worker',
                    style: context.textStyles.headlineMedium?.bold.withColor(Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.category ?? 'Service Provider',
                    style: context.textStyles.bodyLarge?.withColor(Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text('Statistics', style: context.textStyles.titleLarge?.semiBold),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.work,
                    title: 'Total Services',
                    value: myServices.length.toString(),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    icon: Icons.people,
                    title: 'Visitors',
                    value: '${myServices.length * 12}',
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _StatCard(
              icon: Icons.attach_money,
              title: 'Total Earnings',
              value: '\$${myServices.length * 250}',
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Add New Service',
              icon: Icons.add,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddServiceScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 16),
          Text(title, style: context.textStyles.labelLarge?.withColor(color)),
          const SizedBox(height: 4),
          Text(value, style: context.textStyles.headlineSmall?.bold.withColor(color)),
        ],
      ),
    );
  }
}
