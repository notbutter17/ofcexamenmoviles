import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:sales/config/app_config.dart';
import 'package:sales/models/supplier.dart';

enum SupplierSyncResult { created, updated, duplicate, error }

class SupplierService {
  final String apiUrl = AppConfig.apiUrl;

  // Crear proveedor en la API (POST)
  Future<(SupplierSyncResult, int?)> save(Supplier supplier) async {
    var url = Uri.http(apiUrl, '/supplier/suppliers/');

    var response = await http.post(
      url,
      body: convert.jsonEncode(supplier.toJson()),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 201) {
      final json = convert.jsonDecode(response.body);
      return (SupplierSyncResult.created, json['id'] as int);
    }
    if (response.statusCode == 400) return (SupplierSyncResult.duplicate, null);
    return (SupplierSyncResult.error, null);
  }

  // Editar proveedor en la API (PUT)
  Future<SupplierSyncResult> edit(Supplier supplier) async {
    var url = Uri.http(apiUrl, '/supplier/suppliers/${supplier.serverId}/');

    var response = await http.put(
      url,
      body: convert.jsonEncode(supplier.toJson()),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) return SupplierSyncResult.updated;
    return SupplierSyncResult.error;
  }

  // Eliminar proveedor en la API (DELETE)
  Future<void> delete(int serverId) async {
    var url = Uri.http(apiUrl, '/supplier/suppliers/$serverId/');
    var response = await http.delete(url);
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar proveedor');
    }
  }
}
