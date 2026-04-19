import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/enums/spot_status.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import '../../../../../shared/widgets/custom_button.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../providers/spot_provider.dart';

class AddSpotPage extends StatefulWidget {
  const AddSpotPage({super.key});

  @override
  State<AddSpotPage> createState() => _AddSpotPageState();
}

class _AddSpotPageState extends State<AddSpotPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _hourlyPriceController = TextEditingController();
  final _dailyPriceController = TextEditingController();
  final _monthlyPriceController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _landmarkController = TextEditingController();
  
  // Selections
  SpotType _selectedType = SpotType.uncovered;
  final List<String> _selectedVehicles = [];
  final List<String> _selectedAmenities = [];
  final List<File> _images = [];

  final _picker = ImagePicker();

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _images.addAll(pickedFiles.map((pf) => File(pf.path)));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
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
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload at least one image')),
      );
      return;
    }
    if (_selectedVehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one vehicle type')),
      );
      return;
    }

    final spotProvider = context.read<SpotProvider>();
    final ownerId = context.read<AuthProvider>().userId;

    if (ownerId == null) return;

    final success = await spotProvider.addParkingSpot(
      ownerId: ownerId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      spotType: _selectedType,
      vehicleTypes: _selectedVehicles,
      latitude: 12.9716, // Demo default for lat, later replaced by Map Pin
      longitude: 77.5946, // Demo default for lng
      address: SpotAddress(
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
        landmark: _landmarkController.text.trim(),
      ),
      pricing: SpotPricing(
        hourlyRate: double.tryParse(_hourlyPriceController.text) ?? 10.0,
        dailyRate: double.tryParse(_dailyPriceController.text),
        monthlyRate: double.tryParse(_monthlyPriceController.text),
      ),
      amenities: _selectedAmenities,
      imageFiles: _images,
    );

    if (success && mounted) {
      context.pop();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hourlyPriceController.dispose();
    _dailyPriceController.dispose();
    _monthlyPriceController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<SpotProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Parking Spot'),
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
                      _buildSectionTitle('Images'),
                      _buildImagePicker(),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Type & Compatibility'),
                      _buildSpotTypeDropdown(),
                      const SizedBox(height: AppSizes.p16),
                      _buildVehicleChips(),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Pricing (₹)'),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _hourlyPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Hourly Rate *'),
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p16),
                          Expanded(
                            child: TextFormField(
                              controller: _dailyPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Daily (Optional)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p16),
                      TextFormField(
                        controller: _monthlyPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Monthly Rate (Optional)'),
                      ),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Location'),
                      TextFormField(
                        controller: _streetController,
                        decoration: const InputDecoration(labelText: 'Street Address *'),
                        validator: (v) => v == null || v.isEmpty ? 'Street is required' : null,
                      ),
                      const SizedBox(height: AppSizes.p16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              decoration: const InputDecoration(labelText: 'City *'),
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p16),
                          Expanded(
                            child: TextFormField(
                              controller: _stateController,
                              decoration: const InputDecoration(labelText: 'State *'),
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _pincodeController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Pincode *'),
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p16),
                          Expanded(
                            child: TextFormField(
                              controller: _landmarkController,
                              decoration: const InputDecoration(labelText: 'Landmark'),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSizes.p32),
                      _buildSectionTitle('Amenities'),
                      _buildAmenitiesChips(),

                      const SizedBox(height: AppSizes.p48),
                      CustomButton(
                        text: 'Create Parking Spot',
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

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_images.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: AppSizes.p12),
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        image: DecorationImage(
                          image: FileImage(_images[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 16,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        const SizedBox(height: AppSizes.p12),
        ElevatedButton.icon(
          onPressed: _pickImages,
          icon: const Icon(Icons.add_photo_alternate),
          label: const Text('Add Images'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surfaceLight,
            foregroundColor: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildSpotTypeDropdown() {
    return DropdownButtonFormField<SpotType>(
      value: _selectedType,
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
