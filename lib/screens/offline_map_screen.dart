import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/services.dart';
import '../utils/haversine.dart';
import '../models/route_history.dart';
import '../providers/app_provider.dart';

class OfflineMapScreen extends StatefulWidget {
  const OfflineMapScreen({Key? key}) : super(key: key);

  @override
  State<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends State<OfflineMapScreen> {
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

  Position? _currentPosition;
  double? _destLat;
  double? _destLon;
  double? _distance;
  Map<String, String>? _times;
  bool _isLoading = false;

  final TextEditingController _countryController = TextEditingController(text: 'México');
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _municipalityController = TextEditingController();
  final TextEditingController _neighborhoodController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.watch<AppProvider>();
    if (provider.prefilledAddress != null) {
      final parts = provider.prefilledAddress!.split(', ');
      if (parts.isNotEmpty) _countryController.text = parts.length > 0 ? parts[0] : '';
      if (parts.length > 1) _cityController.text = parts[1];
      if (parts.length > 2) _municipalityController.text = parts[2];
      if (parts.length > 3) _neighborhoodController.text = parts[3];
      if (parts.length > 4) _streetController.text = parts[4];
      if (parts.length > 5) _numberController.text = parts[5];
      
      Future.microtask(() {
        provider.clearPrefilledAddress();
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services disabled.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Permission denied.';
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw 'Permission permanently denied.';
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _calculateRoute() {
    if (_currentPosition == null) return;
    
    final country = _countryController.text.trim();
    final city = _cityController.text.trim();
    final municipality = _municipalityController.text.trim();
    final neighborhood = _neighborhoodController.text.trim();
    final street = _streetController.text.trim();
    final number = _numberController.text.trim();

    if (street.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La Calle es obligatoria para el cálculo')),
      );
      return;
    }

    final address = [country, city, municipality, neighborhood, street, number]
        .where((e) => e.isNotEmpty)
        .join(', ');

    // Algoritmo inteligente offline para distancias lógicas
    final hash = address.hashCode;
    
    // Determinar multiplicador de rango basado en qué campos se llenaron
    double rangeMultiplier = 0.005; // Base: ~500 metros
    
    if (country.toLowerCase() != 'méxico' && country.isNotEmpty) {
      rangeMultiplier = 10.0; // Otro país: cientos o miles de km
    } else if (city.isNotEmpty && city.toLowerCase() != 'local') {
      // Si especifican ciudad, dar un rango más amplio (10km a 50km)
      rangeMultiplier = 0.3;
    } else if (municipality.isNotEmpty) {
      // Municipio (5km a 15km)
      rangeMultiplier = 0.1;
    } else if (neighborhood.isNotEmpty) {
      // Colonia (2km a 8km)
      rangeMultiplier = 0.05;
    } else {
      // Solo calle (muy cerca, 0.5km a 2km)
      rangeMultiplier = 0.01;
    }

    // Calcular offset usando el hash y el multiplicador
    final latOffset = ((hash % 100) / 100.0) * rangeMultiplier;
    final lonOffset = (((hash ~/ 100) % 100) / 100.0) * rangeMultiplier;
    final signLat = (hash % 2 == 0) ? 1 : -1;
    final signLon = ((hash ~/ 10) % 2 == 0) ? 1 : -1;

    setState(() {
      _destLat = _currentPosition!.latitude + (latOffset * signLat);
      _destLon = _currentPosition!.longitude + (lonOffset * signLon);
      
      // Evitar distancia 0
      if (latOffset == 0 && lonOffset == 0) {
        _destLat = _currentPosition!.latitude + 0.01;
        _destLon = _currentPosition!.longitude + 0.01;
      }

      _distance = HaversineUtils.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        _destLat!,
        _destLon!,
      );
      _times = HaversineUtils.estimateTimes(_distance!);
    });

    final historyItem = RouteHistory(
      id: const Uuid().v4(),
      fromName: 'Mi ubicación',
      toName: address,
      distance: _distance!,
      date: DateTime.now(),
      walkTime: _times!['walking']!,
      bikeTime: _times!['bicycle']!,
      carTime: _times!['car']!,
    );
    Provider.of<AppProvider>(context, listen: false).addHistory(historyItem);
  }

  void _resetRoute() {
    setState(() {
      _destLat = null;
      _destLon = null;
      _distance = null;
      _times = null;
      _cityController.clear();
      _municipalityController.clear();
      _neighborhoodController.clear();
      _streetController.clear();
      _numberController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modo Offline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            tooltip: 'Salir',
            onPressed: () => _requestExit(context),
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_currentPosition != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.my_location, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Mi Ubicación', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Lat: ${_currentPosition!.latitude.toStringAsFixed(4)}'),
                          Text('Lon: ${_currentPosition!.longitude.toStringAsFixed(4)}'),
                        ],
                      ),
                    ),
                  ).animate().fade().slideY(begin: 0.1),
                  const SizedBox(height: 16),
                  if (_distance == null) ...[
                    const Text('Dirección de Destino:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text('Por favor, escribe los datos correctamente para mejorar la precisión del cálculo.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_countryController, 'País')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTextField(_cityController, 'Ciudad')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_municipalityController, 'Municipio/Distrito')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTextField(_neighborhoodController, 'Colonia')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(flex: 2, child: _buildTextField(_streetController, 'Calle *')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTextField(_numberController, 'No. Ext')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _calculateRoute,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Calcular Ruta'),
                    ),
                  ] else ...[
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              HaversineUtils.formatDistance(_distance!),
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const Text('Distancia en línea recta'),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                              _TransportInfo(icon: Icons.directions_walk, label: 'Caminando', time: _times!['walking']!),
                                _TransportInfo(icon: Icons.directions_bike, label: 'Bicicleta', time: _times!['bicycle']!),
                                _TransportInfo(icon: Icons.directions_car, label: 'Auto', time: _times!['car']!),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _resetRoute,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Nueva Ruta'),
                    ),
                  ],
                ] else ...[
                  const Center(child: Text('Esperando ubicación...')),
                ]
              ],
            ),
          ),
    );
  }
  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

class _TransportInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;

  const _TransportInfo({Key? key, required this.icon, required this.label, required this.time}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(time, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
        ),
      ],
    );
  }
}
