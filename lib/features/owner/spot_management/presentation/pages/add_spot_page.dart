import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/enums/spot_status.dart';
import '../../../../../shared/models/parking_spot_model.dart';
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
  
  // Interactive Map Tagging
  LatLng? _selectedLocation;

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
      spotType: _selectedType.name,
      vehicleTypes: _selectedVehicles,
      latitude: _selectedLocation?.latitude ?? 12.9716, // Map exact pin or fallback
      longitude: _selectedLocation?.longitude ?? 77.5946,
      address: SpotAddress(
        street: '${_streetController.text.trim()} ${_landmarkController.text.trim()}',
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        zipCode: _pincodeController.text.trim(),
        country: 'India',
      ),
      pricing: const SpotPricing(
        hourlyRate: 100.0,
        dailyRate: 800.0,
        weeklyRate: 4500.0,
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
                      const SizedBox(height: AppSizes.p16),
                      const Text('Pin on Map', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      const SizedBox(height: AppSizes.p8),
                      Container(
                        height: 200,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: GoogleMap(
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(12.9716, 77.5946), // Default Bangalore Center
                            zoom: 12,
                          ),
                          myLocationEnabled: true,
                          zoomControlsEnabled: true,
                          onTap: (latLng) {
                            setState(() {
                              _selectedLocation = latLng;
                            });
                          },
                          markers: _selectedLocation != null
                              ? {
                                  Marker(
                                    markerId: const MarkerId('new_spot_pin'),
                                    position: _selectedLocation!,
                                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                                  )
                                }
                              : {},
                        ),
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
