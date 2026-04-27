import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../shared/models/parking_spot_model.dart';
import '../providers/spot_search_provider.dart';

class SpotSearchPage extends StatefulWidget {
  const SpotSearchPage({super.key});

  @override
  State<SpotSearchPage> createState() => _SpotSearchPageState();
}

class _SpotSearchPageState extends State<SpotSearchPage> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? _lastKnownCameraCenter;
  Timer? _debounceTimer;
  bool _isListView = false;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onCameraIdle() {
    if (_lastKnownCameraCenter != null) {
      // Debounce the physical query to prevent spam
      if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        context.read<SpotSearchProvider>().updateCenter(
          _lastKnownCameraCenter!.latitude,
          _lastKnownCameraCenter!.longitude,
        );
      });
    }
  }

  void _showSpotDetails(ParkingSpotModel spot) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SpotDetailsSheet(spot: spot),
    );
  }

  void _showFilterSheet() {
    // Show a bottom sheet purely for the radius slider filter right now
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (context) {
        return const _FilterSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<SpotSearchProvider>();
    final spots = searchProvider.spots;

    final initialCameraPosition = CameraPosition(
      target: LatLng(
        searchProvider.currentCenter.latitude,
        searchProvider.currentCenter.longitude,
      ),
      zoom: 14.0,
    );

    final markers = spots.map((spot) => Marker(
      markerId: MarkerId(spot.id),
      position: LatLng(spot.location.latitude, spot.location.longitude),
      onTap: () => _showSpotDetails(spot),
      infoWindow: InfoWindow(
        title: '₹${spot.pricing.hourlyRate.toStringAsFixed(0)}/hr',
        snippet: spot.spotType,
      ),
    )).toSet();

    final circles = spots.map((spot) => Circle(
      circleId: CircleId(spot.id),
      center: LatLng(spot.location.latitude, spot.location.longitude),
      radius: 12, // Distinct green area 12 meter radius
      fillColor: Colors.green.withValues(alpha: 0.3),
      strokeColor: Colors.green,
      strokeWidth: 2,
    )).toSet();

    return Scaffold(
      body: Stack(
        children: [
          if (!_isListView)
            GoogleMap(
              initialCameraPosition: initialCameraPosition,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              markers: markers,
              circles: circles,
              onMapCreated: (controller) => _controller.complete(controller),
              onCameraMove: (position) {
                _lastKnownCameraCenter = position.target;
              },
              onCameraIdle: _onCameraIdle,
            )
          else
            Container(color: AppColors.background, child: _buildListView(spots)),

          // Top Action Bar Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p16),
              child: Row(
                children: [
                  _FloatingActionButton(
                    icon: Icons.tune_rounded,
                    onTap: _showFilterSheet,
                  ),
                  const Spacer(),
                  _FloatingActionButton(
                    icon: _isListView ? Icons.map_rounded : Icons.list_rounded,
                    onTap: () {
                      setState(() {
                        _isListView = !_isListView;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          // Loading Overlay (Map)
          if (searchProvider.isLoading && !_isListView)
            const Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: CircleAvatar(
                  backgroundColor: AppColors.surfaceLight,
                  radius: 20,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
            ),
        ],
      ),
      // Recenter button
      floatingActionButton: !_isListView ? FloatingActionButton(
        onPressed: () async {
            final controller = await _controller.future;
            controller.animateCamera(CameraUpdate.newCameraPosition(initialCameraPosition));
        },
        backgroundColor: AppColors.surfaceLight,
        child: const Icon(Icons.my_location, color: AppColors.primary),
      ) : null,
    );
  }

  Widget _buildListView(List<ParkingSpotModel> spots) {
    if (context.read<SpotSearchProvider>().isLoading) {
       return _buildShimmerList();
    }
    
    if (spots.isEmpty) {
      return Center(
        child: Text('No spots found in this area.', style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.only(
        top: 80, 
        left: AppSizes.p24, 
        right: AppSizes.p24, 
        bottom: AppSizes.p24,
      ),
      itemCount: spots.length,
      itemBuilder: (context, index) {
        final spot = spots[index];
        return GestureDetector(
          onTap: () => _showSpotDetails(spot),
          child: Container(
            margin: const EdgeInsets.only(bottom: AppSizes.p16),
            padding: const EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    image: spot.images.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(spot.images.first),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: AppSizes.p16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spot.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(spot.location.address.city, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('₹${spot.pricing.hourlyRate.toStringAsFixed(0)}/hr', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.only(
        top: 80, 
        left: AppSizes.p24, 
        right: AppSizes.p24, 
        bottom: AppSizes.p24,
      ),
      itemCount: 5,
      itemBuilder: (context, index) {
         return Shimmer.fromColors(
           baseColor: AppColors.surfaceLight,
           highlightColor: AppColors.surface,
           child: Container(
             margin: const EdgeInsets.only(bottom: AppSizes.p16),
             height: 100,
             decoration: BoxDecoration(
               color: AppColors.surfaceLight,
               borderRadius: BorderRadius.circular(AppSizes.radiusLg),
             ),
           ),
         );
      },
    );
  }
}

class _FloatingActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FloatingActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.textPrimary),
      ),
    );
  }
}

class _SpotDetailsSheet extends StatelessWidget {
  final ParkingSpotModel spot;
  const _SpotDetailsSheet({required this.spot});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      padding: const EdgeInsets.all(AppSizes.p24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('₹${spot.pricing.hourlyRate.toStringAsFixed(0)} / hr', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const Icon(Icons.local_parking, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: AppSizes.p16),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.warning, size: 20),
              const SizedBox(width: 4),
              Text('${spot.averageRating.toStringAsFixed(1)} ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('(${spot.totalReviews} reviews)', style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: AppSizes.p12),
          Text(spot.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(spot.description ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: AppSizes.p24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                final router = GoRouter.of(context);
                router.push('/driver/booking/create', extra: spot);
              },
              child: const Text('Book Now'),
            ),
          ),
          const SizedBox(height: AppSizes.p16),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late double _currentRadius;

  @override
  void initState() {
    super.initState();
    _currentRadius = context.read<SpotSearchProvider>().radiusInKm;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.p24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Search Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSizes.p24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Search Radius', style: TextStyle(color: AppColors.textSecondary)),
              Text('${_currentRadius.toStringAsFixed(1)} km', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: _currentRadius,
            min: 1.0,
            max: 50.0,
            activeColor: AppColors.primary,
            onChanged: (val) {
              setState(() => _currentRadius = val);
            },
            onChangeEnd: (val) {
              context.read<SpotSearchProvider>().updateRadius(val);
            },
          ),
          const SizedBox(height: AppSizes.p24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply'),
            ),
          )
        ],
      ),
    );
  }
}
