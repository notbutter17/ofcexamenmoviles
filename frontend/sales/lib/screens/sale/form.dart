import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/models/client.dart';
import 'package:sales/models/product.dart';
import 'package:sales/providers/sale_provider.dart';

// Un item del carrito: un producto + su cantidad.
class _CartItem {
  final Product product;
  int quantity;
  _CartItem(this.product, this.quantity);

  double get subtotal => product.price * quantity;
}

class SaleFormScreen extends StatefulWidget {
  const SaleFormScreen({super.key});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  Client? selectedClient;
  Product? selectedProduct;
  int quantity = 1;
  final List<_CartItem> _cart = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    context.read<SaleProvider>().loadFormData();
  }

  double get _subtotal => _cart.fold(0.0, (s, i) => s + i.subtotal);
  double get _igv => _subtotal * 0.18;
  double get _total => _subtotal + _igv;

  void _addToCart() {
    if (selectedProduct == null) return;
    final index = _cart.indexWhere((i) => i.product.id == selectedProduct!.id);
    setState(() {
      if (index >= 0) {
        _cart[index].quantity += quantity;
      } else {
        _cart.add(_CartItem(selectedProduct!, quantity));
      }
      selectedProduct = null;
      quantity = 1;
    });
  }

  Future<void> _pagar() async {
    if (selectedClient == null) {
      _msg('Selecciona un cliente');
      return;
    }
    if (_cart.isEmpty) {
      _msg('Agrega al menos un producto');
      return;
    }

    setState(() => _saving = true);
    final details = _cart
        .map((i) => {'product': i.product.id, 'quantity': i.quantity})
        .toList();

    try {
      await context
          .read<SaleProvider>()
          .save(selectedClient!.serverId!, details);
      if (!mounted) return;
      setState(() => _saving = false);

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('✅ Pago realizado'),
          content: Text(
            'Pago simulado exitoso.\nTotal pagado: S/ ${_total.toStringAsFixed(2)}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _msg('Error al registrar la venta: $e');
    }
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaleProvider>();
    final clients = provider.clients;
    final products = provider.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Venta')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cliente',
                style: TextStyle(fontWeight: FontWeight.bold)),
            clients.isEmpty
                ? const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            )
                : DropdownButton<Client>(
              isExpanded: true,
              value: selectedClient,
              hint: const Text('Seleccione un cliente'),
              items: clients
                  .map((c) => DropdownMenuItem(
                  value: c, child: Text(c.name)))
                  .toList(),
              onChanged: (c) => setState(() => selectedClient = c),
            ),
            const Divider(height: 24),
            const Text('Agregar producto',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                  child: products.isEmpty
                      ? const CircularProgressIndicator()
                      : DropdownButton<Product>(
                    isExpanded: true,
                    value: selectedProduct,
                    hint: const Text('Producto'),
                    items: products
                        .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text('${p.name} (S/ ${p.price})'),
                    ))
                        .toList(),
                    onChanged: (p) =>
                        setState(() => selectedProduct = p),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed:
                  quantity > 1 ? () => setState(() => quantity--) : null,
                ),
                Text('$quantity', style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => quantity++),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: selectedProduct == null ? null : _addToCart,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Agregar'),
              ),
            ),
            const Divider(height: 24),
            const Text('Carrito',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: _cart.isEmpty
                  ? const Center(child: Text('Carrito vacío'))
                  : ListView.builder(
                itemCount: _cart.length,
                itemBuilder: (context, index) {
                  final item = _cart[index];
                  return Card(
                    child: ListTile(
                      title: Text(item.product.name),
                      subtitle: Text(
                          '${item.quantity} x S/ ${item.product.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'S/ ${item.subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                setState(() => _cart.removeAt(index)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _totalRow('Subtotal', _subtotal),
            _totalRow('IGV (18%)', _igv),
            _totalRow('TOTAL', _total, bold: true),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _pagar,
                icon: _saving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : const Icon(Icons.payment),
                label: Text(_saving
                    ? 'Procesando...'
                    : 'Pagar S/ ${_total.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, double value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: bold ? Colors.orange.shade800 : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('S/ ${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}