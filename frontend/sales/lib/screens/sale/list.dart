import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/providers/sale_provider.dart';
import 'package:sales/screens/sale/form.dart';

class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key});

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SaleProvider>().loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SaleProvider>().sales;

    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SaleFormScreen()),
          );
          if (!mounted) return;
          context.read<SaleProvider>().loadAll();
        },
        child: const Icon(Icons.add),
      ),
      body: sales.isEmpty
          ? const Center(child: Text('No hay ventas registradas'))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: sales.length,
        itemBuilder: (context, index) {
          final sale = sales[index];
          return Card(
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
                backgroundColor: Colors.orange.shade100,
                child: const Icon(
                  Icons.point_of_sale,
                  color: Colors.orange,
                ),
              ),
              title: Text(
                '${sale.clientName} - ${sale.productName}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Fecha: ${sale.createdAt.split('T')[0]}'),
              trailing: Text(
                'S/ ${sale.total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                  fontSize: 16,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}