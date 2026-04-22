import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../app/router/route_names.dart';
import '../providers/auth_provider.dart';

/// Role selection page shown after registration.
class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  UserRole? _selectedRole;

  Future<void> _handleContinue() async {
    if (_selectedRole == null) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.selectRole(_selectedRole!);

    if (success && mounted) {
      if (_selectedRole!.isOwner) {
        context.go(RouteNames.ownerDashboardPath);
      } else {
        context.go(RouteNames.driverDashboardPath);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: Column(
            children: [
              const SizedBox(height: AppSizes.p48),

              // ── Title ──
              const Text(
                AppStrings.selectRole,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.p8),
              const Text(
                'You can always change this later',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSizes.p48),

              // ── Owner Card ──
              _RoleCard(
                role: UserRole.owner,
                title: AppStrings.roleOwner,
                description: AppStrings.roleOwnerDesc,
                icon: Icons.home_work_rounded,
                isSelected: _selectedRole == UserRole.owner,
                onTap: () => setState(() => _selectedRole = UserRole.owner),
              ),

              const SizedBox(height: AppSizes.p16),

              // ── Driver Card ──
              _RoleCard(
                role: UserRole.driver,
                title: AppStrings.roleDriver,
                description: AppStrings.roleDriverDesc,
                icon: Icons.directions_car_rounded,
                isSelected: _selectedRole == UserRole.driver,
                onTap: () => setState(() => _selectedRole = UserRole.driver),
              ),

              const SizedBox(height: AppSizes.p16),

              // ── Enterprise Card (Coming Soon) ──
              Opacity(
                opacity: 0.6,
                child: _RoleCard(
                  role: UserRole.organization,
                  title: 'Enterprise Portal',
                  description: 'Corporate accounts & bulk parking subscriptions (Coming Soon)',
                  icon: Icons.business_rounded,
                  isSelected: _selectedRole == UserRole.organization,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enterprise Portal is coming soon!')),
                    );
                  },
                ),
              ),

              const Spacer(),

              // ── Continue Button ──
              CustomButton(
                text: 'Continue',
                isLoading: authProvider.isLoading,
                isGradient: false,
                onPressed: _selectedRole != null ? _handleContinue : null,
              ),

              const SizedBox(height: AppSizes.p32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual role selection card.
class _RoleCard extends StatelessWidget {
  final UserRole role;
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: AppSizes.animNormal),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.divider,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p24),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: isSelected
                        ? AppColors.textOnPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSizes.p16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: AppSizes.animFast),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: 2,
                    ),
                    color: isSelected ? AppColors.primary : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
