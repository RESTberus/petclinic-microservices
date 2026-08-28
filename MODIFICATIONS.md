# Modifications Log

This file documents every modification made to the Spring PetClinic Microservices
codebase relative to the pinned upstream commit.

## Upstream Baseline

- **Repository**: <https://github.com/spring-petclinic/spring-petclinic-microservices>
- **Pinned Commit**: `305a1f13e4f961001d4e6cb50a9db51dc3fc5967`
- **Date**: 2026-05-17
- **Technical Stack**: Java 17, Spring Boot 4.0.1, Spring Cloud 2025.1.0

---

## Removed: GenAI Service & AngularJS Frontend

| Path | Change |
|------|--------|
| `spring-petclinic-genai-service/` | Deleted entire module |
| `pom.xml` | Removed `spring-petclinic-genai-service` module entry |
| `spring-petclinic-api-gateway/src/main/resources/application.yml` | Removed `/api/genai/**` route and `genaiCircuitBreaker` filter |
| `spring-petclinic-api-gateway/src/main/resources/static/` | Deleted all AngularJS, HTML, CSS, JS, font, and image assets |
| `spring-petclinic-api-gateway/src/main/java/.../ApiGatewayApplication.java` | Removed the `routerFunction()` bean and `indexHtml` resource that served `static/index.html`; with the frontend deleted, `GET /` threw `FileNotFoundException` (HTTP 500) |
| `docker-compose.yml` | Removed `genai-service` definition and OpenAI environment variables |
| `config/genai-service.yml` | Deleted vendored config file |
| `scripts/run_all.sh` | Removed genai-service startup line |
| `scripts/pushImages.sh` | Removed genai-service push line |
| `scripts/tagImages.sh` | Removed genai-service tag line |

**Reason**: RESTberus exercises REST APIs only. No frontend, chatbot, or API key is needed.

---

## Configuration & OpenAPI

| Path | Change |
|------|--------|
| `spring-petclinic-config-server/src/main/resources/application.yml` | Set default profile to `native`, updated `searchLocations` to `${CONFIG_REPO:file:/config,file:./config}` |
| `config/` | Vendored config files from `spring-petclinic-microservices-config` repository instead of cloning at runtime |
| `config/application.yml` | Added `server.error.include-stacktrace: always`, `include-message: always`, `include-exception: true` for 500 error debugging |
| `pom.xml` & service `pom.xml`s | Added `springdoc-openapi-starter-webmvc-ui` to domain services and `springdoc-openapi-starter-webflux-ui` to API Gateway for `/v3/api-docs` |

**Reason**: Eliminates runtime Git dependency, surfaces error stacktraces for benchmark diagnostics, and generates OpenAPI specifications from runtime endpoints.

---

## Docker / JaCoCo

| Path | Change |
|------|--------|
| `docker/Dockerfile` | Replaced with multi-stage build: Maven build in builder stage, JaCoCo agent + CLI downloaded from Maven Central, compiled classes placed at `/api/classes/`, JAR at `/api/application.jar`, JaCoCo TCP agent on port 12345 |

**Reason**: Matches RESTberus JaCoCo coverage contract (agent at `/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar`, CLI at `/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar`, classes at `/api/classes/`). Sets `JACOCO_CLI` and `JACOCO_CLASSFILES` environment variables for RESTberus's latest JaCoCo provider.

---

## CI/CD

| Path | Change |
|------|--------|
| `.github/workflows/maven-build.yml` | Deleted |
| `.github/workflows/check-pr-template.yml` | Deleted |
| `.github/workflows/images.yml` | New: multi-arch Docker image build matrix for all services, published to GHCR |

**Reason**: Single workflow covers all service images. Original Maven-only and PR-template workflows are not needed.

---

## RESTberus Integration (maintained in RESTberus repo)

| Path (in RESTberus) | Change |
|------|--------|
| `helm/petclinic-microservices/charts/petclinic-microservices/` | New Helm chart deploying all PetClinic services with JaCoCo, capture sidecar on API Gateway |
| `specs/petclinic-microservices/api-gateway.json` | New OpenAPI spec covering Gateway routes to Customers, Vets, and Visits (named after the `api-gateway` service so RESTberus's spec lookup finds it) |
| `.gitignore` | Added `petclinic-microservices/` entry |

**Reason**: RESTberus discovers charts under `helm/<system>/charts/<chart>/` and specs under `specs/<system>/<chart>.json`.

---

## Upstream Files Preserved

All upstream source code in `spring-petclinic-config-server/`, `spring-petclinic-discovery-server/`,
`spring-petclinic-customers-service/`, `spring-petclinic-vets-service/`, `spring-petclinic-visits-service/`,
`spring-petclinic-api-gateway/`, and `spring-petclinic-admin-server/` Java sources are unmodified
(except the gateway `application.yml` route removal noted above).
