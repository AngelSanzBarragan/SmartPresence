# SmartPresence

> *"La digitalización definitiva del control horario del profesorado."*

Sistema integral para el registro y control de presencia en tiempo real del profesorado en centros educativos mediante hardware IoT (ESP32 + RFID), una API REST en Spring Boot con PostgreSQL y una aplicación móvil en Flutter.

---

## Equipo y Roles

* **Ángel Sanz Barragán:** Scrum Master | Hardware (ESP32) | Backend (Spring Boot & Docker)
* **Mark Ruiz Correa:** Product Owner auxiliar | Frontend Móvil (Flutter, UX/UI) | Documentación (LaTeX)

---

## Estado Actual del Proyecto (Fin de Sprint 2)

### Completado
* **Infraestructura:** Base de datos PostgreSQL 15 desplegada en Docker (`smartpresence_db`).
* **Backend (Spring Boot + JPA):**
  * Esquema relacional autogenerado (`profesores` y `registro_fichaje`).
  * `POST /fichaje`: registro automático de `ENTRADA` / `SALIDA` mediante `uidTarjeta`.
  * `GET /profesores`: listado de docentes con estado `enElCentro` y CORS habilitado.
  * `POST /profesores`: alta de profesores con validación de tarjetas duplicadas (`409 Conflict`).
* **Aplicación Móvil (Flutter):**
  * Arquitectura modular (`views/`, `models/`, `services/`).
  * Pantallas de inicio de sesión (`login_view.dart`) y registro (`register_view.dart`) con Firebase Auth.
  * Esqueleto inicial de `home_view.dart`.
* **Documentación:** Memoria técnica en LaTeX (`docs/memoria/`) y presentación del Sprint 2 (`docs/actas/`).

### Próximos Pasos (Sprint 3)
* Completar `home_view.dart` con indicadores semafóricos (verde/rojo) y conectar Flutter con `GET /profesores`.
* Lectura de tarjetas RFID con ESP32 + MFRC522 y envío por Wi-Fi a `POST /fichaje`.
* Endpoint `GET /fichajes` para consultar el historial completo.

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
    ├── hardware/       # Código C++ para ESP32 (Sprint 3)
    └── mobile/         # Aplicación móvil en Flutter