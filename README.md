# 🧠 NeuroFlow — Entrena tu mente

App de entrenamiento cognitivo con 15 juegos para Android.

## 🎮 Juegos incluidos

| Categoría | Juegos |
|---|---|
| 🧠 Memoria | Secuencia Numérica, Memoria Visual, Pares de Cartas, Memoria de Colores |
| ⚡ Velocidad | Tiempo de Reacción, Toca el Objetivo |
| 🔢 Cálculo | Cálculo Mental, Verdadero o Falso |
| 📝 Lenguaje | Palabras Revueltas, Categorías |
| 👁️ Atención | Stroop, Encuentra el Intruso |
| 🧩 Lógica | Siguiente en la Secuencia, Torres de Hanói |
| 🔀 Flexibilidad | Clasificación Dual |

## 📱 Obtener el APK (GitHub Actions)

### Paso 1: Crear repositorio en GitHub
1. Ve a [github.com](https://github.com) → New repository
2. Nombre: `neuroflow` (público)
3. NO inicialices con README

### Paso 2: Subir el código
```bash
cd neuroflow/
git init
git add .
git commit -m "NeuroFlow v1.0 - 15 juegos cognitivos"
git remote add origin https://github.com/TU_USUARIO/neuroflow.git
git branch -M main
git push -u origin main
```

### Paso 3: Obtener el APK
1. Ve a tu repositorio en GitHub
2. Haz clic en la pestaña **Actions**
3. Espera ~5-8 minutos que termine el workflow
4. Haz clic en el workflow completado ✅
5. En la sección **Artifacts** descarga **NeuroFlow-APK**
6. Descomprime el ZIP → obtienes `app-release.apk`

### Paso 4: Instalar en Android
1. Copia el APK a tu teléfono
2. En Android: Ajustes → Seguridad → Fuentes desconocidas ✓
3. Abre el APK desde el explorador de archivos
4. Instalar → Abrir

## ✨ Características

- **15 juegos** en 6 categorías cognitivas
- **Sistema ELO adaptativo** — dificultad infinita que se ajusta a tu nivel
- **Modo Contrarreloj y Zen** por juego
- **Retos diarios rotativos** con puntos bonus
- **Estadísticas avanzadas** con gráficas de progreso
- **Racha semanal** con calendario visual
- **10 insignias** desbloqueables
- **Notificaciones diarias** a la hora que elijas
- **Almacenamiento local** — sin internet requerido

## 🛠️ Estructura del proyecto

```
neuroflow/
├── lib/
│   ├── main.dart
│   ├── models/models.dart
│   ├── services/
│   │   ├── storage_service.dart
│   │   └── notification_service.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── game_select_screen.dart
│   │   ├── game_screen.dart
│   │   ├── stats_screen.dart
│   │   └── settings_screen.dart
│   ├── games/           ← 15 juegos
│   └── widgets/app_theme.dart
├── android/
└── .github/workflows/build-apk.yml
```
