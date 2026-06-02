import 'package:flutter/material.dart';
import 'package:sales/database/database_helper.dart';
import 'package:sales/models/supplier.dart';
import 'package:sales/services/supplier_service.dart';

class SupplierProvider extends ChangeNotifier {
  List<Supplier> _suppliers = [];

  List<Supplier> get suppliers => _suppliers;

  final DatabaseHelper _db = DatabaseHelper();
  final SupplierService _service = SupplierService();

  // Lee SIEMPRE desde SQLite (offline-first)
  Future<void> loadAll() async {
    final rows = await _db.querySuppliers();
    _suppliers = rows.map((row) => Supplier.fromMap(row)).toList();
    notifyListeners();
  }

  Supplier getById(int id) {
    return _suppliers.firstWhere((s) => s.id == id);
  }

  // Guarda local con estado pendiente (is_synced = 0)
  Future<void> save(Supplier supplier) async {
    await _db.insertSupplier(supplier.toMap());
    await loadAll();
  }

  // Edita local y lo vuelve a marcar como pendiente
  Future<void> edit(int id, Supplier supplier) async {
    await _db.updateSupplier(id, {
      'nombre': supplier.nombre,
      'ruc': supplier.ruc,
      'telefono': supplier.telefono,
      'is_synced': 0,
      'server_id': supplier.serverId,
    });
    await loadAll();
  }

  // Elimina local (y en la API si ya estaba sincronizado)
  Future<void> delete(Supplier supplier) async {
    if (supplier.isSynced && supplier.serverId != null) {
      await _service.delete(supplier.serverId!);
    }
    await _db.deleteSupplier(supplier.id);
    await loadAll();
  }

  // Envía SOLO los pendientes a la API y actualiza su estado
  Future<Map<String, int>> sincronizar() async {
    final rows = await _db.queryPendingSuppliers();
    final pending = rows.map((row) => Supplier.fromMap(row)).toList();

    int sincronizados = 0;
    int actualizados = 0;
    int duplicados = 0;
    int errores = 0;

    for (final supplier in pending) {
      if (supplier.serverId == null) {
        // Proveedor nuevo -> POST
        final (result, serverId) = await _service.save(supplier);
        if (result == SupplierSyncResult.created && serverId != null) {
          await _db.updateSupplierSynced(supplier.id, serverId);
          sincronizados++;
        } else if (result == SupplierSyncResult.duplicate) {
          duplicados++;
        } else {
          errores++;
        }
      } else {
        // Proveedor editado -> PUT
        final result = await _service.edit(supplier);
        if (result == SupplierSyncResult.updated) {
          await _db.updateSupplierSyncedOnly(supplier.id);
          actualizados++;
        } else {
          errores++;
        }
      }
    }

    await loadAll();
    return {
      'sincronizados': sincronizados,
      'actualizados': actualizados,
      'duplicados': duplicados,
      'errores': errores,
    };
  }
}
