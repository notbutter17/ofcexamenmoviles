class AppConfig {
  // OJO: solo host:puerto (sin "http://"), porque los services usan
  // Uri.http(apiUrl, '/ruta/'). Uri.http ya agrega el esquema http.
  //
  // - Simulador iOS  -> 127.0.0.1:8000   (apunta al Mac donde corre Django)
  // - Emulador Android -> 10.0.2.2:8000  (alias del localhost de la PC)
  static const String apiUrl = "127.0.0.1:8000";
}
