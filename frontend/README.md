# 📱 Frontend - Mi Anotador (Aplicación Multiplataforma)

Este repositorio contiene la capa de presentación y la interfaz de usuario del proyecto **Mi Anotador**.

**Autor:** Ezequiel Suarez

---

## 🧠 Explicación del Funcionamiento

El frontend está desarrollado utilizando el SDK **Flutter** y el lenguaje de programación **Dart**. Su arquitectura se enfoca en la reactividad, el rendimiento y una experiencia de usuario (UX) fluida, consumiendo los servicios de una API RESTful alojada en Node.js.

### Componentes Principales:
* **Gestión del Estado (Provider):** Se implementó el patrón de diseño *Observer* a través de la librería `Provider` (`ChangeNotifier`). Esto permite centralizar la información vital (como el estado de la sesión, el token de seguridad y la lista de tareas) y redibujar la pantalla automáticamente cada vez que los datos cambian, sin necesidad de recargar la aplicación.
* **Consumo de API y Asincronía:** Utiliza el paquete `http` para realizar peticiones asíncronas (`GET`, `POST`, `PUT`, `DELETE`) al servidor, serializando y deserializando la información en formato JSON hacia objetos nativos de Dart.
* **Interfaz Dinámica y Gestual (UI/UX):** * Renderizado eficiente de listas grandes mediante `ListView.builder`.
    * Integración del widget `Dismissible` para interacciones nativas táctiles (deslizar a la derecha para eliminar, deslizar a la izquierda para archivar).
    * Formularios interactivos con validación lógica de fechas (`showDatePicker`) y actualización en tiempo real.
* **Seguridad en el Cliente:** La navegación está protegida. Si el usuario no posee un Token JWT válido en memoria, el sistema restringe el acceso al tablero principal y lo redirige automáticamente a la pantalla de Login/Registro.

---

## 💻 Forma de Instalación y Ejecución

Sigue estos pasos para compilar y ejecutar la aplicación en tu entorno local (Emulador, Navegador Web o Dispositivo Físico).

### Prerrequisitos
* **Flutter SDK** instalado (v3.0 o superior).
* Un emulador configurado (Android/iOS) o el navegador Google Chrome para la versión web.
* **Importante:** El servidor Backend (Node.js) debe estar en ejecución para que la aplicación funcione correctamente.

### Pasos
1. **Acceder a la carpeta del proyecto:**
   Abre una terminal y navega a la raíz del directorio frontend.

2. **Instalar las dependencias de Dart:**
   Ejecuta el siguiente comando para descargar los paquetes definidos en el archivo `pubspec.yaml` (como `provider`, `http`, `shared_preferences`):
   ```bash
   flutter pub get
   ```

3. **Configuración de la conexión a la API (Opcional):**
   Profe importante! si vas a probar la aplicación en un dispositivo físico conectado por USB, asegúrate de modificar la variable `baseUrl` dentro del archivo `lib/providers/notas_provider.dart`. Debes cambiar `http://127.0.0.1:3000/api` por la dirección IP local de tu computadora (ej: `http://192.168.0.X:3000/api`). Si usas Chrome o un emulador, puedes omitir este paso.

4. **Ejecutar la aplicación:**
   Compila y lanza el proyecto ejecutando:
   ```bash
   flutter run
   ```
   *Selecciona el dispositivo destino (Windows, Chrome, o Emulador Mobile) cuando la consola lo solicite.*