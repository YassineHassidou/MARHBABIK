import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/providers/auth_provider.dart';
import 'package:marhababik360/providers/service_provider.dart';
import 'package:marhababik360/screens/worker/add_service_screen.dart';
import 'package:marhababik360/screens/worker/edit_service_screen.dart';

class WorkerServicesScreen extends StatelessWidget {
  const WorkerServicesScreen({super.key});

  Future<void> _handleDeleteService(BuildContext context, String serviceId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: const Text('Are you sure you want to delete this service?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await context.read<ServiceProvider>().deleteService(serviceId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? 'Service deleted successfully' : 'Failed to delete service')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final serviceProvider = context.watch<ServiceProvider>();
    final user = authProvider.currentUser;
    final myServices = serviceProvider.getServicesByWorkerId(user?.id ?? '');

    return Scaffold(
      appBar: AppBar(
        title: Text('My Services', style: context.textStyles.titleLarge?.bold),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddServiceScreen())),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: myServices.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline, size: 80, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'No services yet',
              style: context.textStyles.titleMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first service to get started',
              style: context.textStyles.bodyMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: AppSpacing.paddingLg,
        itemCount: myServices.length,
        itemBuilder: (context, index) {
          final service = myServices[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    service.images.first,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 150,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.image, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
                Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              service.title,
                              style: context.textStyles.titleLarge?.semiBold,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            service.price,
                            style: context.textStyles.titleMedium?.bold.withColor(Theme.of(context).colorScheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        service.description,
                        style: context.textStyles.bodyMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => EditServiceScreen(service: service)),
                              ),
                              icon: Icon(Icons.edit, size: 18, color: Theme.of(context).colorScheme.primary),
                              label: Text('Edit', style: context.textStyles.labelLarge?.semiBold.withColor(Theme.of(context).colorScheme.primary)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Theme.of(context).colorScheme.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleDeleteService(context, service.id),
                              icon: Icon(Icons.delete, size: 18, color: Theme.of(context).colorScheme.error),
                              label: Text('Delete', style: context.textStyles.labelLarge?.semiBold.withColor(Theme.of(context).colorScheme.error)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Theme.of(context).colorScheme.error),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
