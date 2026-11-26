import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';

import 'package:flutter/material.dart';
import 'package:lais_gps/widgets/compass.dart';

void main() {
  runApp(const KGPSLocatorApp());
}

class KGPSLocatorApp extends StatelessWidget {
  const KGPSLocatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'kGPS-Locator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true, 
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  double? latitude;
  double? longitude;
  double? altitude;
  double heading = 0.0;

  String gpsStatus = "Aguardando GPS...";
  String compassStatus = "Aguardando bússola...";

  StreamSubscription<Position>? gpsSubscription;
  StreamSubscription<CompassEvent>? compassSubscription;

  Waypoint? navegandoPara;

  double latitude = -23.2048746;
  double longitude = -46.1559800;
  double altitude = 760.0;
  double heading = 45.0;

  Waypoint? navegandoPara;

  final List<Waypoint> waypoints = [
    const Waypoint(nome: 'WP001', latitude: -23.164281, longitude: -45.896765),
    const Waypoint(nome: 'WP002', latitude: -23.189425, longitude: -46.026272),
    const Waypoint(nome: 'WP003', latitude: -23.811881, longitude: -45.396372),
  ];

  void navegarPara(Waypoint waypoint) {
    print('Você acionou o Navegar para ${waypoint.nome}');

    setState(() {
      navegandoPara = waypoint;
    });
  }

  void pararNavegacao() {
    if (navegandoPara != null) {
      print('Você parou a Navegar para ${navegandoPara!.nome}');
    }

    setState(() {
      navegandoPara = null;
    });
  }

  Future<void> adicionarWaypoint() async {

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aguardando posição GPS para cadastrar waypoints.'),
        ),
      );
      return;
    }

  final formKey = GlobalKey<FormState>();
  String nomeNovoWaypoint = '';

  final String? nome = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Novo Waypoint'),

        content: From,
      );
    }
  );
  }
  void excluirWaypoint(Waypoint waypoint) {
    print('Você clicou no botão Add Waypoint');
  }
  
  Future<void> iniciarGPS() async {
    try {
      final servicoAtivo = await Geolocator.isLocationServiceEnabled();

      if (!servicoAtivo) {
        setState(() {
          gpsStatus = 'Ative a localização do dispositivo';
        });
        return;
      }

      var permissao = await Geolocator.checkPermission();

      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }

      if (permissao == LocationPermission.denied ||
          permissao == LocationPermission.deniedForever) {
            setState(() {
              gpsStatus = 'Permissão de localização não concedida.';
            });
            return;
          }

          gpsSubscription = 
            Geolocator.getPositionStream(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: 1,
              ),
            ).listen(
              (Position position) {
                if (!mounted) return;

                setState(() {
                  latitude = position.latitude;
                  longitude = position.longitude;
                  altitude = position.altitude;
                  gpsStatus = 'GPS ativo';
                });
              },
              onError: (Object error) {
                if (!mounted) return;

                setState(() {
                  gpsStatus = 'Erro ao obter localização.';
                });

                debugPrint('Erro GPS: $error');
              },
            );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        gpsStatus = 'Falha ao iniciar GPS.';
      });

      debugPrint('Falha GPS: $e');
    }
  }

  void iniciarBussola() {
    compassSubscription = FlutterCompass.events?.listen(
      (CompassEvent event) {
        if (!mounted) return;

        if (event.heading == null) {
          setState(() {
            compassStatus = 'Sensor de bússola indisponível.';
          });
          return;
        }

        setState(() {
          heading = event.heading!;
          compassStatus = 'Bússola ativa';
        });
      },
      onError: (Object error) {
        if (!mounted) return;

        setState(() {
          compassStatus = 'Erro no sensor de bússola.';
        });

        debugPrint('Erro bússola: $error');
      },
    );

    if (compassSubscription == null) {
      setState(() {
        compassStatus = 'Sensor de bússola indisponível.';
      });
    }
  }

  @override
  void initState() {
    super.initState();

    iniciarGPS();
    iniciarBussola();
  }

  @override
  void dispose() {
    gpsSubscription?.cancel();
    compassSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('kGPS-Locator')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            Compass(heading: heading),

            const SizedBox(height: 8),

            Text(
              'Heading: ${heading.toStringAsFixed(1)}°',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _buildLocationInfo(),

            const SizedBox(height: 12),

            if (navegandoPara != null) _buildNavigationInfo(),

            const SizedBox(height: 8),

            Expanded(child: _buildWaypointList()),
          ],
        ),
      ),

      floatingActionButton: navegandoPara != null
        ? FloatingActionButton.extended(
          onPressed: pararNavegacao,
          icon: const Icon(Icons.stop),
          label: const Text('STOP'),
          )
          : null,

        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            onPressed: adicionarWaypoint,
            icon: const Icon(Icons.add_location_alt), 
            label: const Text('Add Waypoint'),
          ),
        ),
      );
    }

    Widget _buildLocationInfo() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _infoRow('Latitude', '${latitude?.toStringAsFixed(6)}°'),
                _infoRow('Longitude', '${longitude?.toStringAsFixed(6)}°'),
                _infoRow(
                  'Altitude', 
                  altitude == null ? '--' : '${altitude.toStringAsFixed(1)}m',
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget _buildNavigationInfo() {
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const Text(
                'NAVEGANDO PARA',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(navegandoPara!.nome, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 4),
              const Text('Azimute: --°  Distância:  -- m'),
            ],
          ),
        ),
      );
    }

    Widget _buildWaypointList() {
      return ListView.builder(
        itemCount: waypoints.length,
        itemBuilder: (context, index) {
          final waypoint = waypoints[index];

          return Dismissible(
            key: ValueKey(waypoint.nome),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, size: 30),
            ),
            onDismissed: (_) {
              excluirWaypoint(waypoint);
            },
            child: ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(waypoint.nome),
              subtitle: Text(
                '${waypoint.latitude.toStringAsFixed(6)}, '
                '${waypoint.longitude.toStringAsFixed(6)}',
              ),
              onLongPress: () {
                navegandoPara(waypoint);
              },
            ),
          );
        }
      );
    }

    Widget _infoRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value),
          ],
        )
      );
    }
}