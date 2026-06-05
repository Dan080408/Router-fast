import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/services.dart';
import '../providers/app_provider.dart';
import '../utils/haversine.dart';
import '../models/route_history.dart';

class OnlineMapScreen extends StatefulWidget {
  const OnlineMapScreen({Key? key}) : super(key: key);

  @override
  State<OnlineMapScreen> createState() => _OnlineMapScreenState();
}

class _OnlineMapScreenState extends State<OnlineMapScreen> {
  Future<void> _requestExit(BuildContext context) async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir de Router Fast?'),
        content: const Text('¿Estás seguro de que deseas salir de la aplicación?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Quedarse'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Salir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (exit == true) {
      SystemNavigator.pop();
    }
  }

  final MapController _mapController = MapController();
  Position? _currentPosition;
  LatLng? _destination;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
      _mapController.move(LatLng(position.latitude, position.longitude), 15);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _onMapTapped(TapPosition tapPosition, LatLng location) {
    setState(() {
      _destination = location;
      
      if (_currentPosition != null) {
        double dist = HaversineUtils.calculateDistance(
          _currentPosition!.latitude, 
          _currentPosition!.longitude, 
          location.latitude, 
          location.longitude
        );
        
        final times = HaversineUtils.estimateTimes(dist);
        
        final historyItem = RouteHistory(
          id: const Uuid().v4(),
          fromName: 'Mi ubicación',
          toName: 'Destino Online',
          distance: dist,
          date: DateTime.now(),
          walkTime: times['walking']!,
          bikeTime: times['bicycle']!,
          carTime: times['car']!,
        );
        Provider.of<AppProvider>(context, listen: false).addHistory(historyItem);
        
        _showRouteInfo(dist, times);
      }
    });
  }

  void _showRouteInfo(double distance, Map<String, String> times) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Text('Ruta Estimada (Online)', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text(HaversineUtils.formatDistance(distance), style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoItem(Icons.directions_walk, 'Caminando', times['walking']!),
                  _infoItem(Icons.directions_bike, 'Bicicleta', times['bicycle']!),
                  _infoItem(Icons.directions_car, 'Auto', times['car']!),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }
    );
  }

  Widget _infoItem(IconData icon, String label, String text) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = context.watch<AppProvider>().isConnected;

    if (!isConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modo Online')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded, size: 80, color: Theme.of(context).colorScheme.error)
                  .animate().shake(duration: 500.ms),
              const SizedBox(height: 24),
              Text(
                'No hay conexión disponible\npara usar el modo online.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ).animate().fade(duration: 400.ms),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modo Online'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            tooltip: 'Salir',
            onPressed: () => _requestExit(context),
          ),
          if (_destination != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Limpiar destino',
              onPressed: () {
                setState(() {
                  _destination = null;
                });
              },
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentPosition != null 
                        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                        : const LatLng(0, 0),
                    initialZoom: 15.0,
                    onTap: _onMapTapped,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.escolardaniel.routerfast',
                    ),
                    PolylineLayer(
                      polylines: [
                        if (_currentPosition != null && _destination != null)
                          Polyline(
                            points: [
                              LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                              _destination!,
                            ],
                            color: Theme.of(context).primaryColor,
                            strokeWidth: 4.0,
                          ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        if (_currentPosition != null)
                          Marker(
                            point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                            width: 80,
                            height: 80,
                            child: const Icon(Icons.location_on, color: Colors.blue, size: 40),
                          ),
                        if (_destination != null)
                          Marker(
                            point: _destination!,
                            width: 80,
                            height: 80,
                            child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                          ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 600.ms),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Toca el mapa para establecer un destino',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().slideY(begin: -1, duration: 400.ms, curve: Curves.easeOut),
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton(
                    onPressed: _getCurrentLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
    );
  }
}
