import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/models/supplier.dart';
import 'package:sales/providers/supplier_provider.dart';

class SupplierFormScreen extends StatefulWidget {
  final Supplier? supplier;

  const SupplierFormScreen({super.key, this.supplier});

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  TextEditingController controllerNombre = TextEditingController();
  TextEditingController controllerRuc = TextEditingController();
  TextEditingController controllerTelefono = TextEditingController();

  @override
  void initState() {
    super.initState();
    final supplier = widget.supplier;
    if (supplier != null) {
      controllerNombre.text = supplier.nombre;
      controllerRuc.text = supplier.ruc;
      controllerTelefono.text = supplier.telefono;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.supplier != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Proveedor' : 'Formulario de Proveedor'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            TextField(
              controller: controllerNombre,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controllerRuc,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'RUC',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controllerTelefono,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                if (controllerNombre.text.trim().isEmpty ||
                    controllerRuc.text.trim().isEmpty ||
                    controllerTelefono.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Completa todos los campos')),
                  );
                  return;
                }
                if (isEditing) {
                  await context.read<SupplierProvider>().edit(
                        widget.supplier!.id,
                        Supplier(
                          widget.supplier!.id,
                          controllerNombre.text.trim(),
                          controllerRuc.text.trim(),
                          controllerTelefono.text.trim(),
                          false,
                          widget.supplier!.serverId,
                        ),
                      );
                } else {
                  await context.read<SupplierProvider>().save(
                        Supplier(
                          0,
                          controllerNombre.text.trim(),
                          controllerRuc.text.trim(),
                          controllerTelefono.text.trim(),
                          false,
                          null,
                        ),
                      );
                }
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: Text(isEditing ? 'Editar' : 'Crear'),
            ),
          ],
        ),
      ),
    );
  }
}
