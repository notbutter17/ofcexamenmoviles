import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final controllerNombre = TextEditingController();
  final controllerRuc = TextEditingController();
  final controllerTelefono = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    if (s != null) {
      controllerNombre.text = s.nombre;
      controllerRuc.text = s.ruc;
      controllerTelefono.text = s.telefono;
    }
  }

  Future<void> _guardar(bool isEditing) async {
    final nombre = controllerNombre.text.trim();
    final ruc = controllerRuc.text.trim();
    final telefono = controllerTelefono.text.trim();

    if (nombre.isEmpty || ruc.isEmpty || telefono.isEmpty) {
      _msg('Completa todos los campos');
      return;
    }
    // RUC: exactamente 11 dígitos
    if (!RegExp(r'^\d{11}$').hasMatch(ruc)) {
      _msg('El RUC debe tener exactamente 11 dígitos');
      return;
    }
    // Teléfono: exactamente 9 dígitos
    if (!RegExp(r'^\d{9}$').hasMatch(telefono)) {
      _msg('El teléfono debe tener exactamente 9 dígitos');
      return;
    }

    if (isEditing) {
      await context.read<SupplierProvider>().edit(
        widget.supplier!.id,
        Supplier(widget.supplier!.id, nombre, ruc, telefono, false,
            widget.supplier!.serverId),
      );
    } else {
      await context.read<SupplierProvider>().save(
        Supplier(0, nombre, ruc, telefono, false, null),
      );
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.supplier != null;

    return Scaffold(
      appBar: AppBar(
          title: Text(isEditing ? 'Editar Proveedor' : 'Nuevo Proveedor')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: controllerNombre,
              decoration: const InputDecoration(
                  labelText: 'Nombre', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controllerRuc,
              keyboardType: TextInputType.number,
              maxLength: 11,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'RUC (11 dígitos)',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controllerTelefono,
              keyboardType: TextInputType.phone,
              maxLength: 9,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Teléfono (9 dígitos)',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _guardar(isEditing),
              child: Text(isEditing ? 'Editar' : 'Crear'),
            ),
          ],
        ),
      ),
    );
  }
}