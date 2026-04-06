# End-to-End DevSecOps Pipeline (Java + Maven + Jenkins + SonarQube + Docker)

This project is a presentation-ready DevSecOps demo that shows how enterprise teams enforce quality and security gates before deployment.

## What You Get

- A Spring Boot REST API (`Student Directory API`)
- Maven build lifecycle with unit tests and JaCoCo code coverage
- Jenkins declarative pipeline (`Jenkinsfile`)
- SonarQube quality scanning and automated quality gate enforcement
- Dockerized deployment after successful quality checks
- One-command local environment startup (`docker-compose` + setup scripts)

## Architecture

- `student-directory-api` (Spring Boot app)
- `jenkins` (CI/CD server and pipeline executor)
- `sonarqube` (code quality and security scanning)
- `postgres` (SonarQube database)

Jenkins executes this flow:

1. Checkout source from GitHub
2. Run `mvn clean test`
3. Generate JaCoCo coverage report
4. Run SonarQube scan
5. Enforce quality gate (pipeline fails if gate fails)
6. Build JAR (`mvn package`)
7. Build Docker image and deploy container

## Project Structure

- `Jenkinsfile` - full CI/CD pipeline
- `docker-compose.yml` - Jenkins + SonarQube + PostgreSQL stack
- `jenkins/Dockerfile` - Jenkins image with Docker CLI, Maven, curl, jq, and plugins
- `src/main/...` - Spring Boot API source
- `src/test/...` - JUnit tests
- `scripts/setup.ps1` - Windows setup/start script
- `scripts/setup.sh` - Linux/macOS setup/start script

## Prerequisites

- Docker Desktop (with Docker Compose)
- Git
- (Optional for local build only) Java 17 + Maven

## Quick Start

### Windows (PowerShell)

```powershell
./scripts/setup.ps1 -Rebuild
```

### Linux/macOS

```bash
chmod +x scripts/setup.sh
./scripts/setup.sh --rebuild
```

After startup:

- Jenkins: `http://localhost:8080`
- SonarQube: `http://localhost:9000`

Default SonarQube credentials:

- username: `admin`
- password: `admin`

Recommended Sonar auth for Jenkins:

1. SonarQube -> My Account -> Security -> Generate Token
2. Put token in `.env` as `SONAR_TOKEN=<your_token>`
3. Recreate Jenkins container:
   - `docker compose up -d --force-recreate jenkins`

## Configure Jenkins Job

1. Open Jenkins (`http://localhost:8080`).
2. Create a new **Pipeline** job.
3. In pipeline config, choose **Pipeline script from SCM**.
4. Set SCM to **Git**, provide your GitHub repository URL.
5. Script path: `Jenkinsfile`.
6. Save and run **Build Now**.

If checkout fails with `couldn't find remote ref refs/heads/main`, set the Jenkins branch specifier to your actual branch (for example `*/master`).

## GitHub Webhook Trigger (for live demo)

1. In Jenkins job config, enable `GitHub hook trigger for GITScm polling`.
2. In GitHub repo settings -> Webhooks, add:
   - Payload URL: `http://<your-machine-ip>:8080/github-webhook/`
   - Content type: `application/json`
   - Trigger: `Just the push event`
3. Push a commit to trigger the pipeline automatically.

## API Endpoints

Base URL after deployment: `http://localhost:8081`

- `GET /api/students`
- `GET /api/students/{id}`
- `POST /api/students`
- `DELETE /api/students/{id}`

Example request:

```bash
curl -X POST http://localhost:8081/api/students \
  -H "Content-Type: application/json" \
  -d '{"name":"Ava","email":"ava@example.com","course":"DevOps"}'
```

## Presentation Demo Script

1. Trigger build with a normal code change -> pipeline should pass.
2. Show Jenkins stages and logs.
3. Open SonarQube dashboard and show quality metrics.
4. Introduce a bad practice (for example a hardcoded secret string in source) and push.
5. Show quality gate failure in Jenkins.
6. Fix issue and push again.
7. Show successful deployment and call API endpoint.

## Useful Commands

Start stack:

```bash
docker compose up -d
```

Stop stack:

```bash
docker compose down
```

Stop and remove volumes:

```bash
docker compose down -v
```

View logs:

```bash
docker compose logs -f jenkins
docker compose logs -f sonarqube
```

## Report Screenshot Checklist

- Jenkins pipeline stage graph (Blue Ocean)
- Jenkins console output for success and failure
- JaCoCo report (`target/site/jacoco/index.html`)
- SonarQube summary dashboard (bugs, vulnerabilities, code smells, quality gate)
- Docker container list showing deployed API
