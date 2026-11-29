# KitSana App (Versión Final Unificada)

Aplicación móvil y de escritorio en **Flutter** para **KitSana**, conectada al backend REST en `/api/v1`.

## Mejoras principales incluidas

- **Sincronizada con kitsana-backend v2 (PostgreSQL/Neon, `/api/v1`):** `lib/api/kitsana_api.dart` lee el formato real `{ ok, tecnicas | perfil | progreso | ranking ... }` y `{ ok:false, error:{ code, message } }`, y lo adapta a los modelos. Usa `/auth/registro`, `/aprendizaje/ruta|progreso|ranking|lecciones/:id/completar`, `/contactos`, `/reportes`, `/tecnicas?edad=&q=&urgente=` y, para administradores, `/situaciones` y `/usuarios`.
- **Estados de la ruta calculados en la app:** el backend marca cada lección `completada: true/false`; la app deriva `actual` (primera pendiente) y `bloqueada` (siguientes).
- **Identidad visual basada en el mockup de Figma (`KitTheme`):** paleta fondo `#DCE7F0`, marino `#002B4D`, celeste `#8ACAFF` y azul `#176AA6`, ajustada para cumplir WCAG 2.2 AA (ver `docs/DISENO.md`). Tipografía **Outfit** (títulos, métricas, botones) + **Plus Jakarta Sans** (lectura), modo de alto contraste y escala de texto ajustable (`90% – 130%`).
- **Modo emergencia sin cuenta:** acceso inmediato a *Guías*, *Evaluar síntomas* y *SOS 123* sin requerir registro previo.
- **Ilustraciones vectoriales animadas (`CustomPainter`):** animaciones dedicadas para las 7 técnicas del catálogo (`rcp`, `atragantamiento`, `hemorragia`, `quemadura`, `herida`, `inmovilizacion`, `desmayo`) y metrónomo háptico/visual a 110 CPM para RCP.

## Ejecución

```bash
flutter pub get
# Emulador Android (usa 10.0.2.2:3000/api/v1 por defecto):
flutter run

# Web o Escritorio (Linux/Windows/macOS):
flutter run -d linux

# Dispositivo físico en red local:
flutter run --dart-define=API_URL=http://TU_IP_LOCAL:3000/api/v1
```

## Conexión con el backend

La app **no se conecta a Neon directamente**: habla con la API del backend (que sí usa el `.env` con `DATABASE_URL`). Antes de abrir la app, deja el backend corriendo (`npm run dev` → `http://localhost:3000/api/v1/health` debe responder `ok: true`).

| Dónde corre la app | URL que usa |
| :--- | :--- |
| Emulador Android | `http://10.0.2.2:3000/api/v1` (automática) |
| Linux / Windows / macOS / web | `http://localhost:3000/api/v1` (automática) |
| Backend en Render (recomendado) | `flutter run --dart-define=API_URL=https://TU-SERVICIO.onrender.com/api/v1` |
| Celular físico (misma red Wi‑Fi) | `flutter run --dart-define=API_URL=http://TU_IP_LOCAL:3000/api/v1` |

## Descargar APK
 Link:   `https://github.com/samuelnunezgonzalez19-blip/kitsana-app/releases/tag/v1.2.0`

## Descargas de Kitsana
Proyecto (ZIP): https://github.com/samuelnunezgonzalez19-blip/kitsana-app/raw/refs/heads/main/kitsana_app.zip
APK: https://github.com/samuelnunezgonzalez19-blip/kitsana-app/releases/download/v1.2.0/app-release.1.apk


