import 'package:flutter/material.dart';
import 'package:sales/models/client.dart';
import 'package:sales/models/product.dart';
import 'package:sales/models/sale.dart';
import 'package:sales/services/client_service.dart';
import 'package:sales/services/product_service.dart';
import 'package:sales/services/sale_service.dart';

class SaleProvider extends ChangeNotifier {
  final SaleService _service = SaleService();
  final ClientService _clientService = ClientService();
  final ProductService _productService = ProductService();

  List<Sale> _sales = [];
  List<Client> _clients = [];
  List<Product> _products = [];

  List<Sale> get sales => _sales;
  List<Client> get clients => _clients;
  List<Product> get products => _products;

  Future<void> loadAll() async {
    _sales = await _service.all();
    notifyListeners();
  }

  Future<void> loadFormData() async {
    _clients = await _clientService.all();
    _products = await _productService.all();
    notifyListeners();
  }

  // Ahora recibe la lista de detalles del carrito.
  Future<void> save(int clientId, List<Map<String, dynamic>> details) async {
    await _service.save(clientId, details);
    await loadAll();
  }
}