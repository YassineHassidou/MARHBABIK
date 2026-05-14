
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/models/service_model.dart';
import 'package:marhababik360/widgets/custom_button.dart';
import 'package:marhababik360/screens/visitor/chat_screen.dart';
import 'package:marhababik360/providers/auth_provider.dart';
import 'dart:convert';

class ServiceDetailsScreen extends StatelessWidget {
  final ServiceModel service;

  const ServiceDetailsScreen({super.key, required this.service});

  bool _isBase64(String str) {
    try {
      base64Decode(str);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.3),
                foregroundColor: Colors.white,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: PageView.builder(
                itemCount: service.images.length,
                itemBuilder: (context, index) {
                  final image = service.images[index];
                  final isBase64Image = _isBase64(image);

                  return isBase64Image
                      ? Image.memory(
                    base64Decode(image),
                    fit: BoxFit.cover,
                  )
                      : Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.image, size: 80, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(service.title, style: context.textStyles.headlineSmall?.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          service.price,
                          style: context.textStyles.titleMedium?.bold.withColor(Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      service.category,
                      style: context.textStyles.labelLarge?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Description', style: context.textStyles.titleLarge?.semiBold),
                  const SizedBox(height: 12),
                  Text(
                    service.description,
                    style: context.textStyles.bodyLarge?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Text('Service Provider', style: context.textStyles.titleLarge?.semiBold),
                  const SizedBox(height: 12),
                  Container(
                    padding: AppSpacing.paddingMd,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) {
                            final worker = authProvider.getUserById(service.workerId);
                            final hasProfilePhoto = worker?.profilePhoto != null;

                            return CircleAvatar(
                              radius: 24,
                              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              backgroundImage: hasProfilePhoto
                                  ? MemoryImage(base64Decode(worker!.profilePhoto!))
                                  : null,
                              child: !hasProfilePhoto
                                  ? Text(
                                service.workerName[0],
                                style: context.textStyles.titleLarge?.semiBold.withColor(Theme.of(context).colorScheme.primary),
                              )
                                  : null,
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(service.workerName, style: context.textStyles.titleMedium?.semiBold),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Text(
                                  service.location,
                                  style: context.textStyles.bodySmall?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Contact Provider',
                    icon: Icons.chat,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            receiverId: service.workerId,
                            receiverName: service.workerName,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}













