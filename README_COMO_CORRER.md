# Examen Parcial II — App de Ventas (sales)

Entrega con **backend Django REST** y **frontend Flutter**.
Implementa las 3 partes del examen:

1. **Proveedor (REST + Provider)** — listado, formulario y detalle.
2. **Proveedor Offline-First (SQLite) + Sincronización** — se guarda local con estado
   *pendiente* y un botón **Sincronizar** lo envía a la API y lo pasa a *sincronizado*.
3. **Venta con Cliente y Producto** — formulario con dos `DropdownButton`
   (clientes y productos cargados desde la API) y listado con fecha, total,
   nombre del cliente y nombre del producto.

---

## Estructura de la entrega

```
sales_examen/
├── backend/        → Proyecto Django (se agregó la app "supplier" = Proveedor)
└── frontend_lib/
    └── lib/        → Carpeta lib COMPLETA del proyecto Flutter (reemplaza tu lib/)
```

> El frontend es solo la carpeta `lib/` porque el resto del proyecto Flutter
> (android, ios, pubspec.yaml, etc.) ya lo tienes. Solo reemplaza tu `lib/`.

---

## 1) Levantar el BACKEND (Django) — en VS Code

El backend usa Docker (Django + PostgreSQL). Desde la carpeta `backend/`:

```bash
docker-compose up --build
```

En **otra terminal**, corre las migraciones (incluye la nueva tabla de Proveedor):

```bash
docker-compose exec web python manage.py makemigrations
docker-compose exec web python manage.py migrate
```

(Opcional) crear usuario admin para entrar a `http://127.0.0.1:8000/admin/`:

```bash
docker-compose exec web python manage.py createsuperuser
```

La API queda en **http://127.0.0.1:8000** sin login (`USE_JWT=false`).

### Endpoints disponibles
| Recurso     | URL                                  |
|-------------|--------------------------------------|
| Categorías  | `/product/categories/`               |
| Productos   | `/product/products/`                 |
| Clientes    | `/client/clients/`                   |
| **Proveedores** | `/supplier/suppliers/`           |
| Ventas      | `/sale/sales/`                       |

> Para la Parte 3 conviene tener **al menos 1 cliente y 1 producto** creados
> (créalos desde la propia app o desde `/admin/`).

---

## 2) Levantar el FRONTEND (Flutter) — en Android Studio

1. Copia la carpeta `frontend_lib/lib/` y **reemplaza** la carpeta `lib/` de tu
   proyecto `sales`.
2. Asegúrate de que tu `pubspec.yaml` tenga estas dependencias (ya las tenías
   porque Category/Cliente funcionan):

   ```yaml
   dependencies:
     http: ^1.0.0
     provider: ^6.0.0
     sqflite: ^2.0.0
     path: ^1.8.0
   ```
   Luego: `flutter pub get`
3. Ejecuta en el **simulador de iOS**:
   ```bash
   flutter run
   ```

### ⚠️ Importante sobre la URL de la API
En `lib/config/app_config.dart` la URL va **sin** `http://`:

```dart
static const String apiUrl = "127.0.0.1:8000";
```

Porque los services usan `Uri.http(apiUrl, '/ruta/')` y `Uri.http` ya agrega el
esquema. Si pones `"http://..."` lanza `FormatException` y NINGUNA petición sale.

- **Simulador iOS** → `127.0.0.1:8000` (apunta al Mac donde corre Django). ✅
- **Emulador Android** → cámbiala a `10.0.2.2:8000`.

---

## 3) Cómo probar cada parte

**Parte 1 y 2 — Proveedor (offline-first):**
- Abre el menú lateral → **Proveedores**.
- Toca **+**, llena nombre/RUC/teléfono y crea. Aparece con ícono **rojo
  (nube tachada) = pendiente** (se guardó en SQLite, sin internet).
- Toca el botón **Sincronizar** (ícono de sync arriba). Los pendientes se
  envían a la API y el ícono cambia a **verde (nube ok) = sincronizado**.
- Toca un proveedor para ver el **detalle** y editar/eliminar.

**Parte 3 — Venta:**
- Menú lateral → **Ventas** → **+**.
- Elige un **Cliente** y un **Producto** en los dropdowns (vienen de la API).
- **Registrar Venta**. El backend calcula el total (con IGV). La lista muestra
  fecha, total, nombre del cliente y nombre del producto.

---

## Arquitectura (igual al patrón de Category/Cliente)

```
models/      → clases Dart (Supplier, Sale, ...)
services/    → llamadas HTTP a la API (Uri.http + http package)
providers/   → ChangeNotifier (estado + lógica), se exponen en main.dart
screens/     → UI (list / form / detail)
database/    → SQLite (database_helper.dart) para offline-first
config/      → AppConfig.apiUrl
```

- **Proveedor** sigue el mismo patrón **offline-first** que **Cliente**:
  la lista lee siempre desde SQLite y la sincronización solo sube los pendientes.
- **Venta** usa la API directamente (no offline): un cliente + un producto
  (cantidad 1); el backend calcula subtotal/IGV/total.

---

## Mini guía para las PREGUNTAS ORALES

- **¿Qué es un Provider?** Una clase `ChangeNotifier` que guarda el estado
  (la lista) y avisa a la UI con `notifyListeners()`. La UI escucha con
  `context.watch<...>()` y dispara acciones con `context.read<...>()`.

- **¿Cómo funciona el offline-first del Proveedor?** Al crear, se guarda en
  **SQLite** con `is_synced = 0` (pendiente). La lista se arma desde SQLite, así
  funciona sin internet. **Sincronizar** toma solo los `is_synced = 0`, los manda
  con `POST` a la API y, si responde `201`, guarda el `server_id` y pone
  `is_synced = 1` (sincronizado).

- **¿Cómo se ve el estado en la lista?** Con un ícono: `cloud_off` rojo =
  pendiente, `cloud_done` verde = sincronizado (ver `screens/supplier/list.dart`).

- **¿Por qué solo se suben los pendientes?** Porque en el provider se consulta
  `queryPendingSuppliers()` (`WHERE is_synced = 0`), no todos.

- **¿De dónde salen los datos de los dropdowns de Venta?** De la API:
  `ClientService.all()` (`/client/clients/`) y `ProductService.all()`
  (`/product/products/`), cargados en `SaleProvider.loadFormData()`.

- **¿Cómo se guarda la Venta?** Se hace `POST /sale/sales/` con
  `{ "client": id, "details": [ { "product": id, "quantity": 1 } ] }`.
  El backend calcula el total con IGV (18%).

- **¿Por qué `127.0.0.1:8000` sin `http://`?** Porque `Uri.http` recibe solo
  `host:puerto` y agrega el esquema él mismo.
```
