# app_parcial

Aplicación Flutter con Firebase Authentication y un feed vertical de videos.

## Funciones

- Registro e inicio de sesión con correo y contraseña.
- Inicio de sesión con Google y Facebook, integrado con Firebase Auth.
- Feed vertical de cuatro videos; solo el video visible se reproduce.
- Tocar el video pausa o reanuda la reproducción. El feed muestra autor,
  descripción, likes, comentarios y una acción para copiar el enlace.
- El botón de cuenta muestra el nombre o correo y cierra las sesiones de
  Firebase, Google y Facebook.

## Capturas

### Inicio de sesión

![Pantalla de inicio de sesión](docs/screenshots/login.png)

### Registro

![Formulario de registro](docs/screenshots/registro.png)

Estas capturas muestran las pantallas de la aplicación; no representan una
autenticación completada. Para documentar el feed y los inicios de sesión reales,
configura los proveedores en Firebase y Meta, inicia sesión en un dispositivo y
agrega una captura o video de esa sesión.

## Firebase

El proyecto Firebase es `app-parcial-4f2ce`. Sus opciones están en
`lib/firebase_options.dart`.

En Firebase Console, habilita Email/Password, Google y Facebook. Para Google
en Android, registra la huella SHA-1 de la clave de depuración en la app
Android de Firebase y vuelve a descargar `android/app/google-services.json`.

En **Authentication > Método de acceso** puedes comprobar el estado de cada
proveedor. En esta captura, correo/contraseña, Google y Facebook aparecen
habilitados:

![Proveedores habilitados en Firebase Authentication](docs/screenshots/firebase-auth-providers.png)

## Configuración de Facebook

El App ID y el Client Token de Meta son valores de configuración del cliente;
no uses ni publiques el **App Secret**.

### Android

Abre `android/local.properties` y agrega los valores de tu app de Meta:

```properties
facebook.appId=TU_APP_ID
facebook.clientToken=TU_CLIENT_TOKEN
```

El archivo `android/local.properties` está excluido de Git. El proyecto genera
con esos valores los recursos que requiere Facebook Login. En Meta, configura
la plataforma Android con el package `com.example.app_parcial`, agrega el hash
de clave de Android y confirma que la URI de redirección de Firebase esté
permitida.

### Web

Compila pasando el App ID como define (no el App Secret):

```powershell
flutter build web --dart-define=FACEBOOK_APP_ID=TU_APP_ID
```

En Meta, habilita Facebook Login para web y autoriza el dominio de desarrollo
(`localhost`) y el dominio donde se publique la app.

### iOS

En Xcode, define `FACEBOOK_APP_ID` y `FACEBOOK_CLIENT_TOKEN` para la
configuración de Runner. `ios/Runner/Info.plist` usa esas variables y contiene
los esquemas de Facebook y Google. La compilación iOS debe probarse en macOS.

## Feed y licencias de video

Los cuatro clips de demostración se cargan desde MDN:

- `flower.mp4` y `friday.mp4`: CC0, dedicados al dominio público.
- `sintel-short.mp4` y `tears-of-steel-battle-clip-medium.mp4`: © Blender
  Foundation, Creative Commons Attribution 3.0. Créditos: Blender Foundation,
  [Sintel](https://durian.blender.org/sharing/) y
  [Tears of Steel](https://studio.blender.org/projects/tears-of-steel/).

Los videos se transmiten desde sus URLs de origen y requieren conexión a
internet.

## Ejecutar y validar

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

El APK de depuración se puede generar con `flutter build apk --debug`.
