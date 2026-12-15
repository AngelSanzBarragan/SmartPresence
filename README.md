# SmartPresence

> *"La digitalización definitiva del control horario del profesorado."*

Sistema integral para el registro y control de presencia en tiempo real del profesorado en centros educativos mediante hardware IoT (ESP32 + RFID), una API REST en Spring Boot con PostgreSQL y una aplicación multiplataforma en Flutter.

---

## Equipo y Roles

* **Ángel Sanz Barragán:** Scrum Master | Hardware (ESP32 & Emulador RFID) | Backend (Spring Boot & Docker)
* **Mark Ruiz Correa:** Product Owner auxiliar | Frontend Móvil (Flutter, UX/UI) | Documentación (LaTeX)

---

## Estado del Proyecto (Fin de Sprint 3 — MVP Completado)

### Infraestructura y Backend (Spring Boot + PostgreSQL)
* Base de datos **PostgreSQL 15** desplegada en contenedor Docker (`smartpresence_db`).
* Esquema relacional autogenerado con JPA (`profesores` y `registro_fichaje`).
* API REST completa con soporte **CORS** habilitado para clientes web y móviles.

| Método | Endpoint | Descripción |
| :--- | :--- | :--- |
| `GET` | `/profesores` | Devuelve el listado de docentes con su estado actual (`enElCentro`). |
| `POST` | `/profesores` | Registra un nuevo profesor validando tarjetas duplicadas (`409 Conflict`). |
| `POST` | `/fichaje` | Registra una `ENTRADA` o `SALIDA` automática a partir de `{"uidTarjeta": "..."}`. Devuelve `404` si la tarjeta no existe. |
| `GET` | `/fichajes` | Devuelve el historial completo de fichajes ordenado del más reciente al más antiguo. |

### Hardware / IoT (`src/hardware/`)
* **Firmware ESP32 (`smartpresence_esp32.ino`):** Código C++ para lector RFID **MFRC522** conectado por bus SPI. Lee el UID en hexadecimal, envía un `POST /fichaje` por Wi-Fi y ofrece feedback visual mediante LED verde (`200 OK`) y LED rojo (`404` / error).
* **Emulador RFID en Python (`simulador_rfid.py`):** Simulador de consola sin dependencias externas que replica el comportamiento exacto del lector físico para realizar pruebas *End-to-End* en local.

### Aplicación Móvil / Web (`src/mobile/`)
* Desarrollada en **Flutter** con arquitectura modular (`models/`, `services/`, `views/`).
* Autenticación de usuarios mediante **Firebase Auth** (`login_view.dart` y `register_view.dart`).
* Panel de presencia en tiempo real (`home_view.dart`) conectado a `GET /profesores` con indicadores semafóricos (**verde:** *En el centro* / **rojo:** *Fuera*), actualización manual (*pull-to-refresh* y botón de recarga) y cierre de sesión.

---

## Guía Rápida de Ejecución (Demo End-to-End)

### Requisitos previos
* **Docker Desktop**
* **Java 17/21** (Maven incluido mediante `mvnw`)
* **Flutter SDK** (con Google Chrome)
* **Python 3**

### 1. Arrancar la base de datos (PostgreSQL)
```bash
cd src/backend/backend
docker compose up -d
```

### 2. Arrancar el Backend (Spring Boot)
Desde IntelliJ IDEA ejecutando `BackendApplication.java` o por terminal:
```bash
./mvnw spring-boot:run
```
La API quedará disponible en `http://localhost:8080`.

### 3. Lanzar la aplicación Flutter
```bash
cd src/mobile
flutter pub get
flutter run -d chrome
```
Inicia sesión (o crea una cuenta nueva) para acceder al panel de profesores en tiempo real.

### 4. Ejecutar el emulador del lector RFID
En una segunda terminal:
```bash
py src/hardware/simulador_rfid.py
```
Selecciona una tarjeta registrada (ej. `1234ABCD`) para alternar entre `ENTRADA` y `SALIDA`, y pulsa el botón de **Actualizar** en la app de Flutter para comprobar el cambio de estado al instante.

---

## Estructura del Repositorio

```text
SmartPresence/
├── README.md
├── docs/
│   ├── actas/          # Presentaciones y actas de sprint
│   ├── adr/            # Registros de decisiones de arquitectura
│   ├── memoria/        # Memoria técnica en LaTeX (.tex) y PDF compilado
│   └── retrospectivas/ # Retrospectivas de cada sprint
└── src/
    ├── backend/        # API REST en Spring Boot y docker-compose.yml
    ├── hardware/       # Firmware ESP32 (smartpresence_esp32.ino) y emulador Python (simulador_rfid.py)
    └── mobile/         # Aplicación multiplataforma en Flutter
```

---

## Documentación

Toda la documentación académica del proyecto se encuentra en la carpeta `docs/`:
* **Memoria técnica:** `docs/memoria/Memoria_SmartPresence.pdf` (fuente en `main.tex`).
* **Actas y presentaciones:** `docs/actas/`.
* **Decisiones de arquitectura (ADRs):** `docs/adr/`.
* **Retrospectivas:** `docs/retrospectivas/`.