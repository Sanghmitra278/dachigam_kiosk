# Dachigam Kiosk — End-to-End Flutter Engineering

A Flutter-based Android kiosk application for exploring Dachigam National Park, extended through a dedicated engineering sandbox to practise the full software development lifecycle — application architecture, backend integration, testing, deployment and production maintenance.

## Project Overview

The original Dachigam Kiosk application is designed for an interactive large-screen visitor experience. This engineering extension focuses on making the application maintainable, testable and reliable while developing practical experience with modern software delivery workflows.

**Project status:** Active development. Production readiness and deployment are not yet verified. Items in the engineering roadmap represent planned implementation rather than completed capabilities.

## Existing Application

- Responsive Flutter interface for large-format Android kiosks.
- Visitor information and exploration of wildlife, flora and park heritage.
- Bird identification and audio playback experience.
- Interactive screensaver and visitor feedback interface.
- Touch-friendly navigation suitable for a kiosk environment.

## Engineering Objectives

- Establish a modular, maintainable application architecture.
- Integrate frontend, backend services and database components.
- Implement predictable state management and centralized error handling.
- Introduce automated testing, continuous integration and release management.
- Configure isolated development, staging and production-like environments.
- Practise monitoring, troubleshooting, load testing and recovery.

## Target System Architecture

The diagram represents the planned engineering architecture, not a deployed system.

```mermaid
flowchart TD
    A["Flutter Android Kiosk"] --> B["Presentation and State Management"]
    B --> C["Domain and Use Cases"]
    C --> D["Repositories and Data Sources"]
    D --> E["REST API"]
    D --> F["Local Cache"]
    E --> G["Backend Service"]
    G --> H["PostgreSQL Database"]
    A -.-> I["Application Diagnostics"]
    G -.-> J["Server Logs and Metrics"]
```

## Technology Stack

| Layer | Technology | Status |
| --- | --- | --- |
| Frontend | Flutter, Dart, Android | Existing |
| Application architecture | Clean Architecture, repository pattern | Planned |
| State management | BLoC / Cubit (subject to existing code review) | Proposed |
| Backend | REST API, Spring Boot | Proposed |
| Database | PostgreSQL | Proposed |
| Local persistence | Appropriate Flutter storage or caching solution | To be evaluated |
| Version control | Git, GitHub | Existing |
| Testing | Flutter unit, widget and integration tests | Planned |
| Automation | GitHub Actions | Planned |
| Containerization | Docker, Docker Compose | Planned |
| Monitoring | Flutter DevTools, Crashlytics or equivalent, server logs | Planned |
| Load testing | k6 or Apache JMeter | To be evaluated |

## Engineering Roadmap

### Phase 1 — Application Architecture

- [ ] Review existing project structure and dependencies.
- [ ] Separate presentation, domain and data responsibilities.
- [ ] Establish dependency injection and repository interfaces.
- [ ] Implement loading, success, empty and error states.
- [ ] Document architectural decisions.

### Phase 2 — Backend and Database

- [ ] Define REST API contracts for a demonstration backend.
- [ ] Configure a PostgreSQL database using synthetic data.
- [ ] Implement input validation and consistent API error responses.
- [ ] Configure connection pooling and appropriate database indexes.
- [ ] Add authentication where required and document endpoint behavior.
- [ ] Implement client-side request timeouts, bounded retries and caching.

### Phase 3 — Testing and Quality

- [ ] Write unit tests for business logic and state management.
- [ ] Add widget tests for essential user interactions.
- [ ] Add integration tests for critical workflows.
- [ ] Use mock services to reproduce API failures.
- [ ] Profile frame rendering, memory usage and responsiveness.
- [ ] Run static analysis and formatting checks.

### Phase 4 — CI/CD and Infrastructure

- [ ] Establish feature branches and pull request workflow.
- [ ] Configure GitHub Actions for linting, testing and automated APK builds.
- [ ] Containerize the demonstration backend and database.
- [ ] Define separate environment configurations and secret handling.
- [ ] Produce versioned, traceable build artifacts.

### Phase 5 — Deployment and Release Management

- [ ] Configure Flutter flavors for development, staging and production-like builds.
- [ ] Deploy the demonstration backend to an isolated staging environment.
- [ ] Validate Android releases against acceptance criteria.
- [ ] Document build signing, release versioning and staged rollout.
- [ ] Practise application and backend rollback procedures separately.
- [ ] Document database migration and recovery procedures.

### Phase 6 — Monitoring and Reliability

- [ ] Introduce crash reporting and diagnostic logging.
- [ ] Monitor API latency, errors and resource utilization.
- [ ] Run controlled load tests against an authorized test backend.
- [ ] Simulate service outages and slow network conditions.
- [ ] Diagnose application crashes and performance regressions.
- [ ] Document incident reports and root cause analysis.

## Target Delivery Workflow

```mermaid
flowchart LR
    A["Feature Branch"] --> B["Pull Request"]
    B --> C["CI Checks"]
    C --> D["Build Artifact"]
    D --> E["Staging Tests"]
    E --> F["Release Approval"]
    F --> G["Production-like Demo"]
    G --> H["Monitoring"]
    H -. "Incident" .-> I["Recovery / Rollback"]
```

The workflow is a planned learning implementation. A release requires passing checks and explicit approval; the sandbox will not deploy to the real visitor kiosk.

## Planned Environment Strategy

| Environment | Purpose |
| --- | --- |
| Development | Local development, debugging and experimental features |
| Staging | Integration testing and pre-release validation |
| Production-like demo | Release simulation in an isolated environment |

Actual client production infrastructure is outside the scope of this sandbox.

## Local Development

### Prerequisites

- Flutter SDK compatible with the project
- Android SDK and Android Studio or VS Code
- Git
- Android emulator or test device

### Run the Flutter application

From an authorized local copy of the existing repository:

```bash
flutter doctor
flutter pub get
flutter run
```

### Quality checks

```bash
flutter analyze
flutter test
```

The test command will require test files to exist. Backend setup, environment configuration and CI/CD instructions will be added as those components are implemented.

## Reliability Exercises

| Scenario | Engineering exercise |
| --- | --- |
| Backend unavailable | Graceful errors, offline experience and recovery |
| Slow API response | Timeout behavior, bounded retries and loading states |
| High concurrent traffic | Measure throughput, latency and error rates |
| New release introduces a regression | Diagnose the issue and restore a stable release |
| Application freezes or crashes | Investigate logs, crash reports and device performance |
| Database query slows down | Inspect queries, execution plans and indexing |
| CI pipeline fails | Identify failing checks and repair the build workflow |

All exercises will be performed against development or authorized test systems. Load-test targets, concurrency and duration will be selected according to available infrastructure.

## Documentation

As the engineering work progresses, the repository will contain documentation for:

- Architecture and design decisions
- API contracts and environment configuration
- Test execution and quality reports
- CI/CD and release procedures
- Deployment and rollback runbooks
- Performance benchmarks and incident analysis

## Security and Data Handling

This engineering exercise will use demonstration services and synthetic data. API keys, signing credentials, database passwords, personal data and restricted client assets must not be committed to source control. Any use or publication of existing project materials must respect applicable permissions.

## Author

**Sanghmitra Maheshwari**  
Flutter Mobile Application Developer | GIS & AI Application Development

GitHub: [Sanghmitra278](https://github.com/Sanghmitra278)
