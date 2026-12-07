# Laboratorio S15–S16 de TECSUP

**Gestión de productos con Flutter y una API REST**

Integrantes originales: **Yefry Calderon** y **Calep Neyra**.

El objetivo es gestionar el inventario desde Android y conservar los registros en MySQL mediante una API REST. La interfaz, el formulario, las validaciones, la búsqueda y el resumen de inventario provienen del laboratorio S13–S14. El ZIP original se conserva en Descargas. Esta edición tiene su propio identificador de Android, `com.example.lab15_16_api`.

## Arquitectura y archivos

```text
Android (Flutter, Material 3) → HTTP/JSON → Express → Sequelize → MySQL

lib/models/       Modelo Producto y serialización JSON
lib/services/     ApiService y configuración de la URL
lib/screens/      Inventario y formulario
lib/widgets/      Resumen calculado con el listado completo
backend/src/      Servidor, conexión, modelo y rutas REST
backend/test/     Pruebas HTTP que requieren una instancia MySQL
test/             Pruebas de Flutter y del cliente HTTP
```

Se verificó Flutter 3.47.5, Dart 3.13.4, Node.js 22.20.0, npm 10.9.3 y MySQL 8.0.30. Los archivos de bloqueo fijan las versiones resueltas. El backend usa Express, Sequelize, mysql2, dotenv y CORS. Flutter usa `http 1.6.0`.

## API

La URL base termina en `/api`. Las respuestas correctas usan `{"data": ...}` y los errores usan `{"error": "mensaje"}`.

| Método | Ruta | Respuesta correcta |
| --- | --- | --- |
| GET | `/api/health` | 200 con el estado de MySQL |
| GET | `/api/productos` | 200 con un arreglo de productos |
| GET | `/api/productos/:id` | 200 con el producto |
| POST | `/api/productos` | 201 con el nuevo producto y cabecera `Location` |
| PUT | `/api/productos/:id` | 200 con el producto actualizado |
| DELETE | `/api/productos/:id` | 200 con el identificador eliminado |

La tabla conserva `id` como entero autoincremental, `nombre` y `descripcion` como texto, `precio` como número de doble precisión y `stock` como entero. Envía el precio y el stock como números JSON. Nombre y descripción son obligatorios. El precio debe ser positivo y el stock debe ser un entero no negativo. La API responde 400 ante datos inválidos, 404 si el recurso no existe, 413 si se supera el límite de tamaño y 503 si la conexión a MySQL falla.

La búsqueda filtra por nombre el último listado recibido. Las métricas usan ese listado completo y se recalculan al registrar, editar o eliminar un producto. El cliente muestra un aviso cuando la API no responde y permite reintentar la carga.

## Inicio en este equipo

El servidor MySQL aislado usa `backend/.mysql/data` y el puerto local 3307. Se creó un usuario propio del laboratorio. El archivo local `backend/.env` ya está configurado y queda fuera de Git. La clave RSA pública de la instancia se configura en `DB_SERVER_PUBLIC_KEY_FILE` para autenticar la conexión local sin aceptar claves de origen desconocido.

Si MySQL está detenido, abre PowerShell y mantén esta terminal abierta:

```powershell
Set-Location 'C:\Users\WINDOWS\Desktop\lab15_16_api\backend'
.\iniciar-mysql-local.ps1
```

En otra terminal, instala las dependencias e inicia la API:

```powershell
Set-Location 'C:\Users\WINDOWS\Desktop\lab15_16_api\backend'
npm.cmd ci
npm.cmd start
```

## Configuración de MySQL en otro equipo

Crea una base y un usuario con acceso únicamente a ella. Desde un cliente MySQL que ya tenga permisos de administración, ejecuta estas sentencias tras reemplazar el marcador por una contraseña propia:

```sql
CREATE DATABASE lab15_16_api CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'lab15_app'@'localhost' IDENTIFIED BY 'REEMPLAZA_CON_TU_CONTRASEÑA';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, INDEX, REFERENCES
  ON lab15_16_api.* TO 'lab15_app'@'localhost';
```

Desde `backend`, ejecuta `Copy-Item .env.example .env` y configura el host, el puerto, la base, el usuario y la contraseña. Si MySQL usa `caching_sha2_password`, indica la ruta de la clave pública RSA de confianza en `DB_SERVER_PUBLIC_KEY_FILE` para esta conexión local. Sequelize crea la tabla cuando arranca la API. Este proyecto empieza con una base MySQL nueva.

## Android y configuraciones de URL

Primero verifica que la API esté activa:

```powershell
Invoke-RestMethod 'http://127.0.0.1:3000/api/health'
```

Si el emulador está cerrado, inicia `Flutter_Lab_API` desde el administrador de dispositivos o con este comando en otra terminal:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd Flutter_Lab_API
```

Para ejecutar Flutter en el emulador estándar de Android:

```powershell
Set-Location 'C:\Users\WINDOWS\Desktop\lab15_16_api'
flutter pub get
flutter devices
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

Sustituye `emulator-5554` por el identificador que muestre `flutter devices`.

Para un celular con depuración USB, conecta el celular y la PC a la misma red de confianza. Configura `HOST=0.0.0.0` en el `.env` del backend, reinicia la API y habilita el acceso al puerto 3000 solo en la red privada si el firewall lo bloquea. Usa `ipconfig` para identificar la IPv4 de la PC y reemplaza los valores de ejemplo:

```powershell
flutter devices
flutter run -d ID_DEL_CELULAR --dart-define=API_BASE_URL=http://192.168.1.50:3000/api
```

Android declara el permiso de Internet. HTTP se permite en la compilación de depuración. Para una API futura con TLS, usa `--dart-define=API_BASE_URL=https://tu-api.example/api`. Las compilaciones de publicación requieren HTTPS. Esta API de laboratorio carece de autenticación de usuarios y se ha configurado para desarrollo local.

## Pruebas

```powershell
Set-Location 'C:\Users\WINDOWS\Desktop\lab15_16_api'
flutter analyze
flutter test
Set-Location .\backend
npm.cmd test
```

Las pruebas de Node crean y eliminan únicamente su registro temporal. Se conectan a MySQL con el `.env` local.

| Verificación | Resultado local |
| --- | --- |
| `flutter analyze` | Sin incidencias. |
| `flutter test` | 8 pruebas aprobadas. Cubren serialización, validación, resumen, manejo de fallos HTTP y la actualización del listado al pulsar Reintentar. |
| `npm.cmd test` | 6 pruebas y subpruebas aprobadas con MySQL 8.0.30. Se verificaron salud, CRUD, repetición de PUT, datos inválidos y HTTP 404. |
| `GET /api/health` | HTTP 200 con `status: ok` y `database: mysql` en el servidor local. |
| Flutter en Android 15 | En Flutter_Lab_API se comprobó la conexión real a la API, el alta, el listado, la edición, la búsqueda, los totales y la eliminación con confirmación. |
| Validación y persistencia en Android | El formulario mostró sus errores. El producto de demostración persistió al cerrar y reabrir la app. |
| Caída y recuperación | Al detener Node, la app mostró el error de conexión. Tras reiniciar la API, Reintentar mostró los productos guardados en MySQL sin reiniciar Flutter. |
| APK de depuración | Compilado para Android x64, instalado y probado en `emulator-5554`. |

La verificación de Android se realizó en el emulador. La conexión desde un celular físico queda por comprobar en su red local.
