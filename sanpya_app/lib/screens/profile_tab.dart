import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_header.dart';
import 'login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _isUpdating = false;

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.cardDark,
        title: Text(tr('sign_out'), style: const TextStyle(color: AppConstants.textPrimary)),
        content: Text(tr('sign_out_confirm'), style: const TextStyle(color: AppConstants.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('cancel'), style: const TextStyle(color: AppConstants.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              
              // Show loading overlay
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );
              
              await AuthService().logout();
              
              if (!mounted) return;
              Navigator.pop(this.context); // Close loading overlay
              
              // Redirect to login
              Navigator.of(this.context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.accentRed),
            child: Text(tr('sign_out')),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    final user = AuthService().currentUser;
    if (user == null) return;

    final nameController = TextEditingController(text: user.name);
    final bioController = TextEditingController(text: user.bio);
    final phoneController = TextEditingController(text: user.phone);
    final countryController = TextEditingController(text: user.country);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(24),
            color: AppConstants.cardDark,
            border: Border.all(color: Colors.transparent),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('edit_profile'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppConstants.textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(color: AppConstants.glassBorder),
                    const SizedBox(height: 16),
                    
                    // Name Field
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: tr('full_name'),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return tr('name_required');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone Field
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: tr('phone_number'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Country Field
                    TextFormField(
                      controller: countryController,
                      decoration: InputDecoration(
                        labelText: tr('country'),
                        prefixIcon: const Icon(Icons.public),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bio Field
                    TextFormField(
                      controller: bioController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: tr('biography'),
                        prefixIcon: const Icon(Icons.description_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          
                          Navigator.pop(context); // Close sheet
                          
                          setState(() {
                            _isUpdating = true;
                          });

                          try {
                            final response = await ApiService().post('/profile/update', {
                              'name': nameController.text.trim(),
                              'bio': bioController.text.trim(),
                              'phone': phoneController.text.trim(),
                              'country': countryController.text.trim(),
                            });

                            if (response['success'] == true) {
                              final updatedUser = User.fromJson(response['user'] as Map<String, dynamic>);
                              await AuthService().updateCurrentUser(updatedUser);
                              
                              if (!mounted) return;
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(tr('update_success')),
                                  backgroundColor: AppConstants.accentGreen,
                                ),
                              );
                            }
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text('${tr('error')}: $e'),
                                backgroundColor: AppConstants.accentRed,
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() {
                                _isUpdating = false;
                              });
                            }
                          }
                        },
                        child: Text(tr('save')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in auth state (so profile updates redraw immediately)
    return ListenableBuilder(
      listenable: AuthService(),
      builder: (context, child) {
        final user = AuthService().currentUser;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header
                  GradientHeader(
                    title: tr('student_profile'),
                    subtitle: tr('portal_settings'),
                    height: 120,
                  ),

                  if (_isUpdating)
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: LinearProgressIndicator(color: AppConstants.secondaryCyan),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // Avatar card
                        GlassCard(
                          borderRadius: 24,
                          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                          child: Column(
                            children: [
                              // Avatar circle
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppConstants.secondaryCyan, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppConstants.secondaryCyan.withValues(alpha: 0.2),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty
                                      ? Image.network(
                                          user.avatarUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stack) => const Icon(
                                            Icons.person,
                                            size: 60,
                                            color: AppConstants.textSecondary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.person,
                                          size: 60,
                                          color: AppConstants.textSecondary,
                                        ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // Name & Email
                              Text(
                                user?.name ?? tr('not_specified'),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.email ?? tr('not_specified'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppConstants.textSecondary,
                                ),
                              ),

                              if (user?.bio != null && user!.bio!.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                const Divider(color: AppConstants.glassBorder),
                                const SizedBox(height: 12),
                                Text(
                                  user.bio!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: AppConstants.textPrimary.withValues(alpha: 0.75),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Information Details
                        GlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _buildInfoRow(Icons.badge_outlined, tr('role_label'), user?.role.toUpperCase() ?? tr('student_label').toUpperCase()),
                              const Divider(color: AppConstants.glassBorder, height: 24),
                              _buildInfoRow(Icons.phone_outlined, tr('phone_number'), user?.phone ?? tr('not_specified')),
                              const Divider(color: AppConstants.glassBorder, height: 24),
                              _buildInfoRow(Icons.public, tr('country'), user?.country ?? tr('not_specified')),
                              const Divider(color: AppConstants.glassBorder, height: 24),
                              _buildInfoRow(
                                Icons.verified_user_outlined,
                                tr('status_label'),
                                user?.status.toUpperCase() ?? tr('status_active').toUpperCase(),
                                color: user?.status == 'active' ? AppConstants.accentGreen : AppConstants.accentRed,
                              ),
                              const Divider(color: AppConstants.glassBorder, height: 24),
                              _buildLanguageSelectionRow(),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Profile Actions
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _showEditProfileDialog,
                                icon: const Icon(Icons.edit_outlined),
                                label: Text(tr('edit_profile')),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppConstants.textPrimary,
                                  side: const BorderSide(color: AppConstants.glassBorder),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _handleLogout,
                                icon: const Icon(Icons.logout_rounded),
                                label: Text(tr('sign_out')),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.accentRed.withValues(alpha: 0.15),
                                  foregroundColor: AppConstants.accentRed,
                                  elevation: 0,
                                  side: BorderSide(color: AppConstants.accentRed.withValues(alpha: 0.3)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppConstants.navClearance),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageSelectionRow() {
    return Row(
      children: [
        const Icon(Icons.language_outlined, color: AppConstants.textSecondary, size: 20),
        const SizedBox(width: 16),
        Text(
          tr('app_language'),
          style: const TextStyle(
            fontSize: 13,
            color: AppConstants.textSecondary,
          ),
        ),
        const Spacer(),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: LanguageService().currentLanguage.value,
            dropdownColor: AppConstants.cardDark,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
            icon: const Icon(Icons.arrow_drop_down, color: AppConstants.textSecondary),
            items: [
              DropdownMenuItem(
                value: 'my',
                child: Text(tr('myanmar')),
              ),
              DropdownMenuItem(
                value: 'en',
                child: Text(tr('english')),
              ),
            ],
            onChanged: (lang) {
              if (lang != null) {
                LanguageService().setLanguage(lang);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value, {Color? color}) {
    return Row(
      children: [
        Icon(icon, color: AppConstants.textSecondary, size: 20),
        const SizedBox(width: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: AppConstants.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color ?? AppConstants.textPrimary,
          ),
        ),
      ],
    );
  }
}
