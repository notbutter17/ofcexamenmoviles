import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/models/client.dart';
import 'package:sales/models/product.dart';
import 'package:sales/providers/sale_provider.dart';

class SaleFormScreen extends StatefulWidget {
  const SaleFormScreen({super.key});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  Client? selectedClient;
  Product? selectedProduct;

  @override
  void initState() {
    super.initState();
    // Carga clientes y productos desde la API para los dropdowns
    context.read<SaleProvider>().loadFormData();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaleProvider>();
    final clients = provider.clients;
    final products = provider.products;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulario de Venta'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cliente'),
            clients.isEmpty
                ? const CircularProgressIndicator()
                : DropdownButton<Client>(
                    isExpanded: true,
                    value: selectedClient,
                    hint: const Text('Seleccione un cliente'),
                    items: clients
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (c) => setState(() => selectedClient = c),
                  ),
            const SizedBox(height: 20),
            const Text('Producto'),
            products.isEmpty
                ? const CircularProgressIndicator()
                : DropdownButton<Product>(
                    isExpanded: true,
                    value: selectedProduct,
                    hint: const Text('Seleccione un producto'),
                    items: products
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text('${p.name} (S/ ${p.price})'),
                            ))
                        .toList(),
                    onChanged: (p) => setState(() => selectedProduct = p),
                  ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: (selectedClient == null || selectedProduct == null)
                  ? null
                  : () async {
                      await context.read<SaleProvider>().save(
                            selectedClient!.serverId!,
                            selectedProduct!.id,
                          );
                      if (!mounted) return;
                      Navigator.pop(context);
                    },
              child: const Text('Registrar Venta'),
            ),
          ],
        ),
      ),
    );
  }
}
