# SportsMatch+ Mobile
SportsMatch+ es una aplicación mobile que permite a usuarios jugadores crear eventos deportivos, buscar canchas, reservar espacios físicos y coordinar partidos de forma simple e intuitiva. Este módulo corresponde a la nueva implementación **en Flutter**, que reemplaza la versión previa basada en React Native (EXPO).

## Objetivo del proyecto
El objetivo principal de esta versión es garantizar la continuidad, mantenibilidad y escalabilidad de la app mobile, mediante un refactoring completo y una migración tecnológica desde React Native a Flutter. La nueva app:

- Reproduce 1:1 las funcionalidades existentes.  
- Mantiene la experiencia de usuario original.  
- Cumple los requisitos técnicos para publicación en App Store y Google Play.  
- Mejora la mantenibilidad del código, reduciendo la deuda técnica.

---

## Tecnologías principales

- **Flutter**: Framework para desarrollo multiplataforma (Android / iOS)
- **Dart**: Lenguaje de programación de la app
- **MercadoPago SDK**: Integración para pagos
- **HTTP Client / Dio**: Consumo de APIs RESTful
- **Geohash**: Para representación geográfica de ubicaciones
- **Provider / Riverpod / Bloc (según implementación final)**: Gestión de estado
- **Clean Architecture / MVVM**: Estructura del código

---
## Estructura del proyecto

```
lib/
├── models/ # Modelos de datos
├── services/ # Servicios de negocio y consumo de APIs
├── screens/ # Pantallas
├── widgets/ # Componentes reutilizables
├── utils/ # Helpers y utilidades generales
└── main.dart # Punto de entrada de la aplicación
```
---

## Requisitos previos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) versión 3.10 o superior
- Android Studio o Xcode para emuladores
- Dispositivo físico o emulador configurado
- Acceso a las APIs backend (configurado en archivos de entorno)

---

## Configuración del entorno

### 1. Clonar el repositorio

```bash
git clone https://github.com/tu-organizacion/sportsmatch-mobile-flutter.git
cd sportsmatch-mobile-flutter
```

### 2. Instalar las dependencias

`flutter pub get`

### 3. Definir variables de entorno
En la raíz del proyecto crear un archivo `.env` que contenga:
```text
API_URL=<backend_url>
```
