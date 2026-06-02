import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:sales/config/app_config.dart';
import 'package:sales/models/sale.dart';

class SaleService {
  final String apiUrl = AppConfig.apiUrl;

  // Listar ventas desde la API
  Future<List<Sale>> all() async {
    var url = Uri.http(apiUrl, '/sale/sales/');
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var jsonResponse = convert.jsonDecode(response.body) as List<dynamic>;
      return jsonResponse.map((json) => Sale.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar ventas');
    }
  }

  // Guardar venta: un cliente + un producto (cantidad 1).
  // El backend calcula subtotal, IGV y total.
  Future<void> save(int clientId, int productId) async {
    var url = Uri.http(apiUrl, '/sale/sales/');

    var body = {
      'client': clientId,
      'details': [
        {'product': productId, 'quantity': 1},
      ],
    };

    var response = await http.post(
      url,
      body: convert.jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 201) {
      throw Exception('Error al guardar venta');
    }
  }
}
