import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/providers/auth_provider.dart';
import 'package:marhababik360/widgets/custom_button.dart';
import 'package:marhababik360/widgets/custom_text_field.dart';
import 'package:marhababik360/screens/common/role_selection_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:typed_data';

class VisitorProfileScreen extends StatefulWidget {
  const VisitorProfileScreen({super.key});

  @override
  State<VisitorProfileScreen> createState() => _VisitorProfileScreenState();
}

class _VisitorProfileScreenState extends State<VisitorProfileScreen> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _ageController;
  late TextEditingController _cnController;
  String? _selectedPhotoBase64;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _ageController = TextEditingController(text: user?.age?.toString() ?? '');
    _cnController = TextEditingController(text: user?.cn ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _cnController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.updateProfile(
      fullName: _fullNameController.text.trim(),
      age: int.tryParse(_ageController.text),
      cn: _cnController.text.trim().isEmpty ? null : _cnController.text.trim(),
      profilePhoto: _selectedPhotoBase64,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _isEditing = false;
        _selectedPhotoBase64 = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        _selectedPhotoBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
              (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: context.textStyles.titleLarge?.bold),
        centerTitle: false,
        actions: [
          if (!_isEditing)
            IconButton(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    backgroundImage: _selectedPhotoBase64 != null
                        ? MemoryImage(base64Decode(_selectedPhotoBase64!))
                        : (user?.profilePhoto != null
                        ? MemoryImage(base64Decode(user!.profilePhoto!))
                        : null),
                    child: (_selectedPhotoBase64 == null && user?.profilePhoto == null)
                        ? Text(
                      user?.fullName[0].toUpperCase() ?? 'U',
                      style: context.textStyles.displayMedium?.bold.withColor(Theme.of(context).colorScheme.primary),
                    )
                        : null,
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                          ),
                          child: Icon(Icons.camera_alt, size: 20, color: Theme.of(context).colorScheme.onPrimary),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              if (_isEditing) ...[
                CustomTextField(
                  label: 'Full Name',
                  icon: Icons.person,
                  controller: _fullNameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your full name';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Age',
                  icon: Icons.cake,
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your age';
                    final age = int.tryParse(value);
                    if (age == null || age < 13) return 'Invalid age';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'CN',
                  icon: Icons.badge,
                  controller: _cnController,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Save Changes',
                  onPressed: _handleUpdate,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  text: 'Cancel',
                  onPressed: () => setState(() {
                    _isEditing = false;
                    _selectedPhotoBase64 = null;
                  }),
                  isOutlined: true,
                ),
              ] else ...[
                _ProfileInfoCard(
                  icon: Icons.person,
                  label: 'Full Name',
                  value: user?.fullName ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _ProfileInfoCard(
                  icon: Icons.email,
                  label: 'Email',
                  value: user?.email ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _ProfileInfoCard(
                  icon: Icons.cake,
                  label: 'Age',
                  value: user?.age?.toString() ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _ProfileInfoCard(
                  icon: Icons.badge,
                  label: 'CN',
                  value: user?.cn ?? 'Not provided',
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Logout',
                  onPressed: _handleLogout,
                  isOutlined: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textStyles.labelMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(value, style: context.textStyles.bodyLarge?.semiBold),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
