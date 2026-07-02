# 🧰 Mi Caja de Herramientas - Flutter App

App multifuncional con 8 herramientas. Desarrollada con Flutter.

## 📱 Vistas incluidas
1. **Inicio** - Menú principal con imagen de caja de herramientas
2. **Predictor de Género** - API: api.genderize.io (azul = masculino, rosa = femenino)
3. **Predictor de Edad** - API: api.agify.io (joven/adulto/anciano con imagen)
4. **Universidades** - API: adamix.net/proxy.php — nombre, dominio y link
5. **Clima RD** - API: open-meteo.com — Santo Domingo, pronóstico 7 días
6. **Pokédex** - API: pokeapi.co — foto, exp. base, habilidades y sonido
7. **Noticias WordPress** - API: wptavern.com/wp-json/wp/v2/posts — titular, resumen y link
8. **Acerca de** - Foto, datos de contacto y redes sociales

---

## 🚀 Cómo generar el APK (Android)

### Requisitos previos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado
- Android Studio o VS Code con extensión Flutter
- Java 17+

### Pasos

```bash
# 1. Clonar/abrir el proyecto
cd toolbox_app

# 2. Instalar dependencias
flutter pub get

# 3. Verificar configuración
flutter doctor

# 4. Generar APK de release
flutter build apk --release

# El APK estará en:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 🍎 Para iPhone (iOS)

> ⚠️ **Requiere obligatoriamente una Mac con Xcode** — Apple no permite compilar para iOS en Windows/Linux.

```bash
# En Mac con Xcode instalado:
flutter build ios --release

# Luego abrir Xcode y archivar para distribuir
```

### Alternativa sin Mac: TestFlight con servicio cloud
Usa [Codemagic](https://codemagic.io) o [Appcircle](https://appcircle.io) — servicios gratuitos que compilan en la nube por ti.

---

## 📸 Personalizar tu foto (ícono de app)

1. Pon tu foto en `assets/images/foto.jpg`
2. Instala flutter_launcher_icons:
```bash
flutter pub add flutter_launcher_icons
```
3. Agrega en `pubspec.yaml`:
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/foto.jpg"
```
4. Ejecuta:
```bash
dart run flutter_launcher_icons
```

## 🌐 API usada para noticias WordPress
- **Blog**: WP Tavern (wptavern.com)
- **Endpoint**: `https://wptavern.com/wp-json/wp/v2/posts?per_page=3&_embed`
- Es un blog oficial de noticias de WordPress

---

## ✏️ Personalizar datos de contacto

Edita `lib/screens/about_screen.dart` y cambia:
- Tu nombre
- Tu correo
- Tu número de WhatsApp  
- Tu LinkedIn y GitHub
- Tu foto (ver sección de ícono arriba)

---

## 📦 Dependencias usadas
```yaml
http: ^1.2.0                    # Llamadas a APIs REST
cached_network_image: ^3.3.1    # Imágenes con caché
audioplayers: ^6.0.0            # Sonido del Pokémon
url_launcher: ^6.2.4            # Abrir links externos
flutter_animate: ^4.5.0         # Animaciones
shimmer: ^3.0.0                 # Loading shimmer
```
