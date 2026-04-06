#!/usr/bin/env bash
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
  echo "[ERROR] docker is missing. Install Docker Desktop first."
  exit 1
fi

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "[INFO] Created .env from .env.example"
fi

if [[ "${1:-}" == "--rebuild" ]]; then
  docker compose up -d --build
else
  docker compose up -d
fi

echo "[INFO] Waiting for SonarQube..."
for _ in {1..60}; do
  if curl -fsS "http://localhost:9000/api/system/status" | grep -q '"status":"UP"'; then
    echo "[OK] SonarQube is UP"
    break
  fi
  sleep 5
done

echo "[INFO] Waiting for Jenkins..."
for _ in {1..60}; do
  if curl -fsS "http://localhost:8080/login" >/dev/null; then
    echo "[OK] Jenkins is ready"
    break
  fi
  sleep 5
done

cat <<'EOF'

Setup complete.
- Jenkins   : http://localhost:8080
- SonarQube : http://localhost:9000
- API (after pipeline deploy): http://localhost:8081/api/students

Default Sonar credentials: admin / admin
Next: open README.md for pipeline configuration and webhook setup.
EOF
