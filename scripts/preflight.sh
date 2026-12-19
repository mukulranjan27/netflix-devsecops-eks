#!/usr/bin/env bash
set -euo pipefail

echo "Checking repository safety and required project files..."

if find . -type f \( -name 'secret.txt' -o -name 'kubeconfig' -o -name '*.pem' -o -name '*.key' \) -not -path './.git/*' | grep -q .; then
  echo "ERROR: Potential private credential/configuration file found."
  find . -type f \( -name 'secret.txt' -o -name 'kubeconfig' -o -name '*.pem' -o -name '*.key' \) -not -path './.git/*'
  exit 1
fi

if [ -f .env ]; then
  echo "ERROR: .env exists. Do not commit it."
  exit 1
fi

echo "Core scaffold files:"
for file in README.md Jenkinsfile .gitignore kubernetes/deployment.yaml kubernetes/service.yaml; do
  if [ -f "$file" ]; then
    echo "  OK  $file"
  else
    echo "  MISSING  $file"
  fi
done

echo
echo "Reminder: add and test your application source, package-lock.json, and Dockerfile before running Jenkins."
