# PatientHub — Healthcare Patient Records Management System

## Architecture
- Backend: Java 21, Spring Boot 3.2, Maven
- Database: PostgreSQL 16 with Flyway migrations
- Auth: Spring Security with JWT and bcrypt (12 rounds)
- Messaging: Apache Kafka for audit event sourcing
- Frontend: React 18, Vite, TailwindCSS, shadcn/ui components
- Layered: Controller > Service > Repository (never expose entities to API)
- DTOs for all API boundaries, MapStruct for mapping

## Containerisation
- Every service runs in Docker; nothing requires local install
- Backend: multi-stage build (eclipse-temurin:21-jdk-alpine for build,
  eclipse-temurin:21-jre-alpine for runtime)
- Frontend: multi-stage build (node:20-alpine for build, nginx:alpine to serve)
- nginx.conf proxies /api/* to the backend container
- Docker Compose services: postgres, kafka (KRaft), kafdrop, backend, frontend
- Health checks on all services; backend waits for postgres and kafka
- Single entry point: docker compose up --build

## Data Classification & Encryption
- PHI fields (name, DOB, SSN, diagnoses, medications): encrypted at rest
- JPA AttributeConverter with AES-256-GCM for field-level encryption
- Encryption keys via environment variables (set in docker-compose.yml),
  never hardcoded in source
- Non-PHI operational data (timestamps, internal IDs): standard storage
- API responses MUST filter fields based on the requesting user's role

## Security Requirements
- JWT authentication with bcrypt password hashing (12 rounds)
- Password policy: 12+ chars, mixed case, numbers, special characters
- Role hierarchy: ADMIN > PHYSICIAN > NURSE > BILLING > RECEPTIONIST
- Field-level access control enforced at the service layer:
    BILLING: insurance fields, billing codes (no diagnoses/clinical notes)
    NURSE: vitals, medications, allergies (no billing info)
    PHYSICIAN: full clinical record including diagnoses and notes
    RECEPTIONIST: name, contact info, insurance provider name only
- Rate limiting: 5 login attempts per minute per IP
- CORS restricted to frontend container origin only

## Audit & Compliance
- Every data access publishes Kafka event to 'phi-access-audit' topic
- Audit events: who, what, when, which patient, which fields, user role
- Separate 'phi-modification-audit' topic for create/update/delete
- Kafka topics with infinite retention (append-only, immutable)
- Log output MUST mask/redact ALL PHI — never log names, SSNs, medical data

## Frontend Design & Compliance UI
- Professional healthcare aesthetic: slate/blue/white, clean typography
- Sidebar navigation: Dashboard, Patients, Audit Log (admin), Settings
- Login page: PatientHub branding, medical cross icon, password strength bar
- Patient dashboard: searchable/sortable table with role-filtered columns
    RECEPTIONIST sees: Name, MRN, Contact Info, Insurance Provider
    NURSE sees: Name, MRN, Medications, Allergies, Last Visit
    PHYSICIAN sees: Name, MRN, Diagnoses, Medications, Last Visit
    BILLING sees: Name, MRN, Insurance Provider, Billing Code, Balance
- Patient detail view: card-based layout, grouped by data category
    Sensitive fields show as '••••••' with lock icon by default
    Click-to-reveal with dialog: 'Accessing full SSN will be logged'
    Fields the current role cannot access are hidden entirely
- Current user role displayed in top nav bar at all times
- Audit activity panel (admin): real-time feed from Kafka via SSE
    Colour-coded: green=normal, amber=unusual, red=emergency access
- Toast notifications with audit confirmation ('Access logged')
- Data classification badges on field groups: PHI, PII, General

## Data Integrity
- Optimistic locking (@Version) on patient records
- All monetary values as BigDecimal, never float/double
- Jakarta Bean Validation on all DTOs
- Database constraints for referential integrity

## Code Quality
- RFC 7807 Problem Detail error responses
- Integration tests with Testcontainers (PostgreSQL + Kafka)
- SpringDoc OpenAPI documentation
