import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/providers/service_provider.dart';
import 'package:marhababik360/models/service_model.dart';
import 'package:marhababik360/widgets/custom_button.dart';
import 'package:marhababik360/widgets/custom_text_field.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:typed_data';

class EditServiceScreen extends StatefulWidget {
  final ServiceModel service;

  const EditServiceScreen({super.key, required this.service});

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _locationController;
  late List<String> _serviceImages;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.service.title);
    _descriptionController = TextEditingController(text: widget.service.description);
    _priceController = TextEditingController(text: widget.service.price);
    _locationController = TextEditingController(text: widget.service.location);
    _serviceImages = List.from(widget.service.images);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdateService() async {
    if (!_formKey.currentState!.validate()) return;

    final serviceProvider = context.read<ServiceProvider>();

    final updatedService = widget.service.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      price: _priceController.text.trim(),
      location: _locationController.text.trim(),
      images: _serviceImages,
      updatedAt: DateTime.now(),
    );

    final success = await serviceProvider.updateService(updatedService);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service updated successfully')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update service')),
      );
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      for (var image in images) {
        final Uint8List bytes = await image.readAsBytes();
        setState(() {
          _serviceImages.add(base64Encode(bytes));
        });
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _serviceImages.removeAt(index);
    });
  }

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
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Service', style: context.textStyles.titleLarge?.bold),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Category: ${widget.service.category}',
                        style: context.textStyles.bodyMedium?.semiBold.withColor(Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                label: 'Service Title',
                icon: Icons.title,
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter service title';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description',
                icon: Icons.description,
                controller: _descriptionController,
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter description';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Price',
                icon: Icons.attach_money,
                controller: _priceController,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter price';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Location',
                icon: Icons.location_on,
                controller: _locationController,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter location';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Service Photos', style: context.textStyles.titleMedium?.semiBold),
                      TextButton.icon(
                        onPressed: _pickImages,
                        icon: Icon(Icons.add_photo_alternate, size: 20, color: Theme.of(context).colorScheme.primary),
                        label: Text('Add More', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_serviceImages.isEmpty)
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, size: 48, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(height: 12),
                              Text(
                                'Tap to add service photos',
                                style: context.textStyles.bodyLarge?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _serviceImages.length,
                        itemBuilder: (context, index) {
                          final image = _serviceImages[index];
                          final isBase64Image = _isBase64(image);

                          return Container(
                            margin: const EdgeInsets.only(right: 12),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: isBase64Image
                                      ? Image.memory(
                                    base64Decode(image),
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                      : Image.network(
                                    image,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 120,
                                      height: 120,
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      child: Icon(Icons.image, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removeImage(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close, size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Update Service',
                onPressed: _handleUpdateService,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
