import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

/// Profile page shared between owner and driver.
/// Phase 8 will implement full profile editing.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _showEditProfileSheet(BuildContext context, AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditProfileSheet(authProvider: authProvider),
    );
  }

  void _showVehiclesSheet(BuildContext context, AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VehiclesSheet(authProvider: authProvider),
    );
  }

  void _showBankDetailsSheet(BuildContext context, AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BankDetailsSheet(authProvider: authProvider),
    );
  }

  void _showLegalPoliciesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _LegalPoliciesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Column(
          children: [
            const SizedBox(height: AppSizes.p16),

            // ── Profile Avatar ──
            Container(
              width: AppSizes.avatarXl,
              height: AppSizes.avatarXl,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  user?.displayName.isNotEmpty == true
                      ? user!.displayName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSizes.p16),

            // ── Name & Role ──
            Text(
              user?.displayName ?? 'Unknown User',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p12,
                vertical: AppSizes.p4,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusRound),
              ),
              child: Text(
                user?.role.displayName ?? 'User',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: AppSizes.p32),

            // ── Menu Items ──
            _ProfileMenuItem(
              icon: Icons.person_outline_rounded,
              title: AppStrings.editProfile,
              onTap: () => _showEditProfileSheet(context, authProvider),
            ),
            if (authProvider.isDriver)
              _ProfileMenuItem(
                icon: Icons.directions_car_outlined,
                title: AppStrings.myVehicles,
                onTap: () => _showVehiclesSheet(context, authProvider),
              ),
            if (authProvider.isOwner)
              _ProfileMenuItem(
                icon: Icons.account_balance_outlined,
                title: AppStrings.bankDetails,
                onTap: () => _showBankDetailsSheet(context, authProvider),
              ),
            _ProfileMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              onTap: () {},
            ),
            _ProfileMenuItem(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              onTap: () {},
            ),
            _ProfileMenuItem(
              icon: Icons.info_outline_rounded,
              title: 'About',
              onTap: () {},
            ),
            _ProfileMenuItem(
              icon: Icons.policy_outlined,
              title: 'Legal Policies (Privacy & Terms)',
              onTap: () => _showLegalPoliciesSheet(context),
            ),

            const SizedBox(height: AppSizes.p16),

            // ── Logout ──
            _ProfileMenuItem(
              icon: Icons.logout_rounded,
              title: AppStrings.logout,
              isDestructive: true,
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Log Out'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text(AppStrings.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          AppStrings.logout,
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  await authProvider.signOut();
                }
              },
            ),

            const SizedBox(height: AppSizes.p32),

            // ── App Version ──
            const Text(
              'ParkEase v1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p4),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color, size: 22),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
            size: 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p4,
          ),
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final AuthProvider authProvider;
  const _EditProfileSheet({required this.authProvider});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.authProvider.user?.displayName);
    _phoneController = TextEditingController(text: widget.authProvider.user?.phoneNumber);
  }

  Future<void> _submit() async {
    final profileProvider = context.read<ProfileProvider>();
    final uid = widget.authProvider.userId;
    if (uid == null) return;
    final ok = await profileProvider.updateProfile(uid, {
      'displayName': _nameController.text.trim(),
      'phoneNumber': _phoneController.text.trim(),
    });

    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.p24,
        right: AppSizes.p24,
        top: AppSizes.p24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.p24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSizes.p16),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Display Name')),
          const SizedBox(height: AppSizes.p16),
          TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
          const SizedBox(height: AppSizes.p24),
          CustomButton(text: 'Save Changes', isLoading: profileProvider.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}

class _VehiclesSheet extends StatefulWidget {
  final AuthProvider authProvider;
  const _VehiclesSheet({required this.authProvider});

  @override
  State<_VehiclesSheet> createState() => _VehiclesSheetState();
}

class _VehiclesSheetState extends State<_VehiclesSheet> {
  late TextEditingController _plateController;

  @override
  void initState() {
    super.initState();
    _plateController = TextEditingController();
  }

  Future<void> _submit() async {
    final profileProvider = context.read<ProfileProvider>();
    final uid = widget.authProvider.userId;
    if (uid == null) return;

    final currentVehicles = List<String>.from(widget.authProvider.user?.vehicles ?? []);
    final plate = _plateController.text.trim().toUpperCase();
    if(plate.isEmpty) return;

    if(!currentVehicles.contains(plate)) {
       currentVehicles.add(plate);
    }

    final ok = await profileProvider.updateVehicles(uid, currentVehicles);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final currentVehicles = widget.authProvider.user?.vehicles ?? [];

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.p24,
        right: AppSizes.p24,
        top: AppSizes.p24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.p24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Vehicles', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSizes.p16),
          if (currentVehicles.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              children: currentVehicles.map((v) => Chip(
                label: Text(v),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () async {
                  final uid = widget.authProvider.userId;
                  if (uid != null) {
                     final updated = List<String>.from(currentVehicles)..remove(v);
                     await context.read<ProfileProvider>().updateVehicles(uid, updated);
                  }
                },
              )).toList(),
            ),
            const SizedBox(height: AppSizes.p16),
          ],
          TextField(controller: _plateController, decoration: const InputDecoration(labelText: 'New License Plate')),
          const SizedBox(height: AppSizes.p24),
          CustomButton(text: 'Add Vehicle', isLoading: profileProvider.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}

class _BankDetailsSheet extends StatefulWidget {
  final AuthProvider authProvider;
  const _BankDetailsSheet({required this.authProvider});

  @override
  State<_BankDetailsSheet> createState() => _BankDetailsSheetState();
}

class _BankDetailsSheetState extends State<_BankDetailsSheet> {
  late TextEditingController _acctController;
  late TextEditingController _ifscController;

  @override
  void initState() {
    super.initState();
    final existing = widget.authProvider.user?.bankAccount;
    _acctController = TextEditingController(text: existing?.accountNumber);
    _ifscController = TextEditingController(text: existing?.ifscCode);
  }

  Future<void> _submit() async {
    final profileProvider = context.read<ProfileProvider>();
    final uid = widget.authProvider.userId;
    if (uid == null) return;
    
    final ok = await profileProvider.updateBankDetails(uid, _acctController.text.trim(), _ifscController.text.trim());
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.p24,
        right: AppSizes.p24,
        top: AppSizes.p24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.p24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bank details for payouts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSizes.p16),
          TextField(controller: _acctController, decoration: const InputDecoration(labelText: 'Account Number')),
          const SizedBox(height: AppSizes.p16),
          TextField(controller: _ifscController, decoration: const InputDecoration(labelText: 'IFSC Code')),
          const SizedBox(height: AppSizes.p24),
          CustomButton(text: 'Save Details', isLoading: profileProvider.isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}

class _LegalPoliciesSheet extends StatelessWidget {
  const _LegalPoliciesSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(AppSizes.p24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Legal Policies',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: const Text(
                '''
# Privacy Policy
Your privacy is critically important to us. By using the app, you grant explicitly authorized consent for:
- Location Data tracking exclusively during navigational mapping views and active bookings.
- Camera and Image Library permission usage dedicated strictly to lot photography uploads.

We securely proxy all financial constraints explicitly through third-party encrypted processors. ParkEase does not store your card history.

# Terms of Service
- Drivers must declare active license plate structures properly.
- Abandoned vehicles on Owner boundaries bypass our liability coverage scope and must be settled natively via administrative resolution paths.
- All Data configurations remain stored in secure zero-trust identity frameworks mapped directly to backend identifiers protecting your anonymity.

*Please review the external ParkEase compliance document for the comprehensive list of rules.*
                ''',
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
