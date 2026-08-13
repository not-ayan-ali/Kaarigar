import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:handymatch/constants/app_theme.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/services/firestore_service.dart';

class MapScreen extends StatefulWidget {
  final String uid;

  const MapScreen({super.key, required this.uid});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  String? _selectedTrade;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;

      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Workers')),
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: isDarkMode
                          ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                          : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.handymatch.handymatch',
                    ),
                    StreamBuilder<QuerySnapshot>(
                      stream: _firestoreService.getAllWorkersStream(trade: _selectedTrade),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          print('MapScreen: stream error: ${snapshot.error}');
                          return const MarkerLayer(markers: []);
                        }
                        if (!snapshot.hasData) return const MarkerLayer(markers: []);

                        final allDocs = snapshot.data!.docs;
                        print('MapScreen: received ${allDocs.length} workers from stream');

                        final markers = allDocs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final location = data['location'] as GeoPoint?;
                          if (location == null) {
                            print('MapScreen: skipping worker ${data['name'] ?? doc.id} — no location GeoPoint');
                            return null;
                          }
                          return Marker(
                            point: LatLng(location.latitude, location.longitude),
                            child: GestureDetector(
                              onTap: () => _showWorkerDetails(data),
                              child: Icon(tradeIcons[data['trade']] ?? Icons.person, color: AppColors.primary),
                            ),
                          );
                        }).whereType<Marker>().toList();

                        print('MapScreen: built ${markers.length} markers');

                        return MarkerClusterLayerWidget(
                          options: MarkerClusterLayerOptions(
                            markers: markers,
                            builder: (context, markers) => Container(
                              decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                              child: Center(child: Text(markers.length.toString(), style: const TextStyle(color: Colors.white))),
                            ),
                          ),
                        );
                      },
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                          child: const Icon(Icons.circle, color: Colors.blue, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
                _buildTradeFilter(),
              ],
            ),
    );
  }

  Widget _buildTradeFilter() {
    return Positioned(
      top: 10,
      left: 10,
      right: 10,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: DropdownButton<String>(
            isExpanded: true,
            hint: const Text('Filter by trade'),
            value: _selectedTrade,
            items: [null, ...tradeIcons.keys].map((trade) => DropdownMenuItem(
              value: trade,
              child: Text(trade == null ? 'All' : capitalize(trade)),
            )).toList(),
            onChanged: (value) => setState(() => _selectedTrade = value),
          ),
        ),
      ),
    );
  }

  void _showWorkerDetails(Map<String, dynamic> worker) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(worker['name'], style: Theme.of(context).textTheme.headlineSmall),
            Text(worker['trade']),
            Text('Price: ${worker['priceMin']} - ${worker['priceMax']}'),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: FilledButton(onPressed: () {}, child: const Text('View Profile'))),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Message'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
