import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/providers/supplier_provider.dart';
import 'package:sales/screens/supplier/form.dart';

class SupplierDetailScreen extends StatefulWidget {
  final int idSupplier;

  const SupplierDetailScreen({super.key, required this.idSupplier});

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final supplier =
        context.watch<SupplierProvider>().getById(widget.idSupplier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Proveedor'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(children: [const Text('ID: '), Text(supplier.id.toString())]),
            Row(children: [const Text('Nombre: '), Text(supplier.nombre)]),
            Row(children: [const Text('RUC: '), Text(supplier.ruc)]),
            Row(children: [const Text('Teléfono: '), Text(supplier.telefono)]),
            Row(
              children: [
                const Text('Estado: '),
                Text(supplier.isSynced ? 'sincronizado' : 'pendiente'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: const ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(Colors.red),
                  ),
                  onPressed: () async {
                    await context.read<SupplierProvider>().delete(supplier);
                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Eliminar',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SupplierFormScreen(supplier: supplier),
                      ),
                    );
                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                  child: const Text('Editar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
