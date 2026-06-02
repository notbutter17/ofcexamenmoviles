# sales — Frontend Flutter (Examen Parcial II)

App de ventas con módulos: Categorías, Productos, Clientes, **Proveedores**
(offline-first + sincronización) y **Ventas** (dropdowns de cliente y producto).

## Requisitos
- Flutter SDK (stable)
- Backend Django corriendo en `http://127.0.0.1:8000` (ver carpeta `backend/`)

## Cómo correr

```bash
flutter pub get
flutter run        # con el simulador de iOS abierto
```

## URL de la API
`lib/config/app_config.dart`:
```dart
static const String apiUrl = "127.0.0.1:8000"; // iOS simulator
// Emulador Android -> "10.0.2.2:8000"
```
(Sin `http://`, porque los services usan `Uri.http(apiUrl, '/ruta/')`.)

## Si faltaran las carpetas nativas (android/ios)
Si abriste el zip y no aparecen `android/` o `ios/`, dentro de esta carpeta corre:
```bash
flutter create .
```
Eso regenera las carpetas nativas para tu versión de Flutter **sin tocar** `lib/`
ni `pubspec.yaml`. Luego `flutter pub get` y `flutter run`.
