import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/enums/spot_status.dart';
import '../../../../../shared/models/parking_spot_model.dart';
import '../../../../../shared/widgets/custom_button.dart';
import '../providers/spot_provider.dart';

class EditSpotPage extends StatefulWidget {
  final ParkingSpotModel spot;
  const EditSpotPage({super.key, required this.spot});

  @override
  State<EditSpotPage> createState() => _EditSpotPageState();
}

class _EditSpotPageState extends State<EditSpotPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  
  // Selections
  late SpotType _selectedType;
  late List<String> _selectedVehicles;
  late List<String> _selectedAmenities;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.spot.title);
    _descriptionController = TextEditingController(text: widget.spot.description);

    
    _selectedType = SpotType.values.firstWhere((e) => e.name == widget.spot.spotType, orElse: () => SpotType.uncovered);
    _selectedVehicles = List.from(widget.spot.vehicleTypes);
    _selectedAmenities = List.from(widget.spot.amenities);
  }

  void _toggleVehicle(String type) {
    setState(() {
      if (_selectedVehicles.contains(type)) {
        _selectedVehicles.remove(type);
      } else {
        _selectedVehicles.add(type);
      }
    });
  }

  void _toggleAmenity(String amenity) {
    setState(() {
      if (_selectedAmenities.contains(amenity)) {
        _selectedAmenities.remove(amenity);
      } else {
        _selectedAmenities.add(amenity);
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one vehicle type')),
      );
      return;
    }

    final spotProvider = context.read<SpotProvider>();

    final success = await spotProvider.updateParkingSpot(
      existingSpot: widget.spot,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      spotType: _selectedType.name,
      vehicleTypes: _selectedVehicles,
      pricing: const SpotPricing(
        hourlyRate: 100.0,
        dailyRate: 800.0,
        weeklyRate: 4500.0,
      ),
      amenities: _selectedAmenities,
    );

    if (success && mounted) {
      context.pop();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<SpotProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Parking Spot'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.p24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle('Spot Details'),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'Spot Title', hintText: 'e.g. Covered parking near Metro'),
                        validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                      ),
                      const SizedBox(height: AppSizes.p16),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Description'),
                      ),
                      
                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Type & Compatibility'),
                      _buildSpotTypeDropdown(),
                      const SizedBox(height: AppSizes.p16),
                      _buildVehicleChips(),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Pricing (₹)'),
                      Card(
                        elevation: 0,
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: const Padding(
                          padding: EdgeInsets.all(AppSizes.p16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Standard Platform Earnings',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              SizedBox(height: 8),
                              Text('• Hourly charge: ₹100 / hour'),
                              Text('• Daily charge: ₹800 / day'),
                              Text('• Weekly charge: ₹4,500 / week'),
                              SizedBox(height: 8),
                              Text(
                                'Note: To guarantee consistency, ParkEase manages standard pricing platform-wide.',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              )
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Amenities'),
                      _buildAmenitiesChips(),

                      const SizedBox(height: AppSizes.p48),
                      // Submit Button
                      CustomButton(
                        text: 'Save Changes',
                        isLoading: isLoading,
                        isGradient: false,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSizes.p48),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSpotTypeDropdown() {
    return DropdownButtonFormField<SpotType>(
      initialValue: _selectedType,
      decoration: const InputDecoration(labelText: 'Spot Type'),
      items: SpotType.values.map((type) {
        return DropdownMenuItem(
          value: type,
          child: Row(
            children: [
              Icon(type.icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: AppSizes.p12),
              Text(type.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedType = val);
      },
    );
  }

  Widget _buildVehicleChips() {
    final vehicles = ['car', 'bike', 'suv', 'van'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Allowed Vehicles', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: AppSizes.p8),
        Wrap(
          spacing: AppSizes.p8,
          runSpacing: AppSizes.p8,
          children: vehicles.map((v) {
            final isSelected = _selectedVehicles.contains(v);
            return FilterChip(
              label: Text(v.toUpperCase()),
              selected: isSelected,
              onSelected: (_) => _toggleVehicle(v),
              selectedColor: AppColors.primary.withValues(alpha: 0.15),
              checkmarkColor: AppColors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAmenitiesChips() {
    final list = [
      {'val': 'cctv', 'label': 'CCTV'},
      {'val': 'covered', 'label': 'Covered'},
      {'val': '24x7', 'label': '24/7 Access'},
      {'val': 'ev_charging', 'label': 'EV Charger'},
      {'val': 'security_guard', 'label': 'Security Guard'}
    ];
    return Wrap(
      spacing: AppSizes.p8,
      runSpacing: AppSizes.p8,
      children: list.map((a) {
        final val = a['val']!;
        final label = a['label']!;
        final isSelected = _selectedAmenities.contains(val);
        return FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) => _toggleAmenity(val),
          selectedColor: AppColors.primary.withValues(alpha: 0.15),
          checkmarkColor: AppColors.primary,
        );
      }).toList(),
    );
  }
}
