import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/providers/client_provider.dart';
import 'package:sales/screens/client/form.dart';

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({super.key});

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    context.read<ClientProvider>().loadAll();
  }

  Future<void> _sincronizar() async {
    setState(() => _syncing = true);
    final result = await context.read<ClientProvider>().sincronizar();
    if (!mounted) return;
    setState(() => _syncing = false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sincronización completa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('✅ Creados: ${result['sincronizados']}'),
            Text('🔄 Actualizados: ${result['actualizados']}'),
            Text('⚠️ Ya existían: ${result['duplicados']}'),
            Text('❌ Errores: ${result['errores']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmarEliminar(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final clients = context.watch<ClientProvider>().clients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        actions: [
          _syncing
              ? const Padding(
            padding: EdgeInsets.all(14.0),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            ),
          )
              : IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sincronizar',
            onPressed: _sincronizar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ClientFormScreen()),
          );
          if (!mounted) return;
          context.read<ClientProvider>().loadAll();
        },
        child: const Icon(Icons.add),
      ),
      body: clients.isEmpty
          ? const Center(child: Text('No hay clientes registrados'))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: clients.length,
        itemBuilder: (context, index) {
          final client = clients[index];
          final synced = client.isSynced;
          return Dismissible(
            key: Key(client.id.toString()),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _confirmarEliminar(context),
            onDismissed: (_) async {
              await context.read<ClientProvider>().delete(client);
            },
            background: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: synced
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  child: Icon(
                    synced ? Icons.cloud_done : Icons.cloud_off,
                    color: synced ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(
                  client.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(client.documentNumber),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ClientFormScreen(client: client),
                    ),
                  );
                  if (!mounted) return;
                  context.read<ClientProvider>().loadAll();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}