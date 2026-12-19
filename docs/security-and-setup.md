# Secure setup checklist

## Secrets

- Do not upload `.env`, kubeconfig files, cloud credentials, API tokens, SMTP app passwords, private keys, or Jenkins credential exports.
- Use `.env.example` only for variable names and harmless placeholders.
- Store pipeline secrets in Jenkins Credentials.
- Use an IAM role attached to the Jenkins EC2 instance where possible.
- Treat any credential that has appeared in a shared document, screenshot, terminal recording, or Git history as exposed. Revoke or rotate it.

## AWS and Kubernetes

- Use least-privilege IAM policies rather than AdministratorAccess for routine pipeline operations.
- Limit EKS cluster access to the Jenkins deployment role and authorized operators.
- Keep the Kubernetes API endpoint private where feasible.
- Use Kubernetes RBAC and namespaces.
- Avoid putting credentials directly in manifests; use an approved secret manager or external-secrets integration.

## Jenkins

- Do not expose Jenkins directly to the public internet.
- Restrict administrative access and configure authentication.
- Keep plugins and Jenkins updated.
- Avoid `chmod 777 /var/run/docker.sock`; access to the Docker socket is effectively privileged host access.
- Prefer isolated agents and short-lived credentials.

## Network and monitoring

- Restrict SonarQube, Prometheus, Grafana, and Node Exporter ports to trusted networks.
- Change default passwords immediately.
- Use HTTPS/reverse proxies for web interfaces.
- Do not publish dashboards containing sensitive infrastructure details.
