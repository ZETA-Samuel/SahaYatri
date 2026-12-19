
import 'package:flutter/material.dart';
import 'services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = false;
  bool isConnected = false;

  String status = 'Connection not tested';

  List<Map<String, dynamic>> buses = [];

  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      isConnected = false;
      status = 'Connecting to Django...';
    });

    try {
      final connected = await ApiService.checkHealth();

      if (!connected) {
        throw Exception('Health check failed');
      }

      final busData = await ApiService.getBuses();

      if (!mounted) return;

      setState(() {
        isConnected = true;
        status = 'Django connected successfully!';
        buses = busData;
      });

      debugPrint('Connected: $connected');
      debugPrint('Buses: $busData');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'Connection failed: $e';
        isConnected = false;
        buses = [];
      });

      debugPrint('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SahaYatri'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              isConnected
                  ? Icons.check_circle
                  : Icons.cloud_outlined,
              color: isConnected
                  ? Colors.green
                  : Colors.grey,
              size: 64,
            ),

            const SizedBox(height: 16),

            Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : testConnection,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Test Connection'),
            ),

            const SizedBox(height: 24),

            Text(
              'Buses received: ${buses.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: ListView.builder(
                itemCount: buses.length,
                itemBuilder: (context, index) {
                  final bus = buses[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.directions_bus,
                      ),

                      title: Text(
                        'Bus ${bus['number']} - ${bus['name']}',
                      ),

                      subtitle: Text(
                        bus['status'].toString(),
                      ),

                      trailing: Text(
                        bus['eta'].toString(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
