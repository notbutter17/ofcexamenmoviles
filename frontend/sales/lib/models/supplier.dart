class Supplier {
  final int id;
  final String nombre;
  final String ruc;
  final String telefono;
  final bool isSynced;
  final int? serverId;

  Supplier(
    this.id,
    this.nombre,
    this.ruc,
    this.telefono,
    this.isSynced,
    this.serverId,
  );

  // Desde SQLite (incluye estado de sincronización)
  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      map['id'],
      map['nombre'].toString(),
      map['ruc'].toString(),
      map['telefono'].toString(),
      map['is_synced'] == 1,
      map['server_id'] as int?,
    );
  }

  // Para guardar en SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id,
      'nombre': nombre,
      'ruc': ruc,
      'telefono': telefono,
      'is_synced': isSynced ? 1 : 0,
      'server_id': serverId,
    };
  }

  // Para enviar a la API (Django)
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'ruc': ruc,
      'telefono': telefono,
    };
  }
}
