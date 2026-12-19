# Netflix Clone – End-to-End DevSecOps CI/CD Pipeline

A portfolio project demonstrating an automated CI/CD workflow for a Netflix-style web application using Jenkins, AWS, Terraform, Docker, Kubernetes, and DevSecOps scanning tools.

> **Repository contents note:** The uploaded material contained implementation notes, architecture diagrams, and a Kubernetes kubeconfig, but did not include the actual Netflix application source code or Terraform module files. This repository is a clean, safe-to-publish project scaffold with documentation and reusable pipeline/deployment templates. Add your application source and your own tested Terraform files before claiming the pipeline is fully reproducible.

## Architecture

![Netflix Clone DevSecOps Architecture](docs/architecture.png)

### Workflow

1. Developer pushes code to GitHub.
2. A GitHub webhook triggers Jenkins.
3. Jenkins checks out the source and runs code-quality and security checks.
4. Docker builds and tags the application image.
5. Trivy scans the filesystem and container image.
6. Jenkins pushes the image to Docker Hub (or another registry).
7. Jenkins deploys the image to AWS EKS using Kubernetes manifests.
8. Prometheus collects metrics; Grafana visualizes them. Jenkins can send email notifications.

## Technology stack

| Area | Tools |
|---|---|
| Source control | Git, GitHub |
| CI/CD | Jenkins, Declarative Pipeline |
| Code quality | SonarQube |
| Dependency security | npm audit, OWASP Dependency-Check (optional) |
| Vulnerability scanning | Trivy filesystem and image scans |
| Containerization | Docker |
| Container registry | Docker Hub |
| Infrastructure | AWS, Terraform, Amazon EKS |
| Orchestration | Kubernetes, kubectl |
| Monitoring | Prometheus, Grafana, Node Exporter |
| Notifications | Jenkins Email Extension (optional) |

## Repository layout

```text
.
├── README.md
├── Jenkinsfile
├── .gitignore
├── .dockerignore
├── .env.example
├── sonar-project.properties
├── docs/
│   ├── architecture.png
│   ├── implementation-notes.md
│   └── security-and-setup.md
├── kubernetes/
│   ├── deployment.yaml
│   └── service.yaml
├── monitoring/
│   └── prometheus.yml
├── terraform/
│   └── README.md
└── scripts/
    └── preflight.sh
```

## Prerequisites

- GitHub repository containing the application source code.
- A working `Dockerfile` in the repository root.
- Node.js application with `package.json` and a committed lockfile (`package-lock.json`).
- Jenkins with Git, Pipeline, NodeJS, SonarQube Scanner, Docker Pipeline, and Credentials Binding plugins.
- SonarQube server configured in Jenkins as `sonar-server`.
- Trivy installed on the Jenkins agent.
- Docker Engine available to the Jenkins agent.
- AWS CLI and kubectl installed on the deployment agent.
- AWS permissions to push to the target registry (if using ECR) and deploy to the EKS cluster.

## Jenkins credentials and configuration

Create these credentials in **Manage Jenkins → Credentials**. Never commit their values.

| Jenkins ID | Type | Purpose |
|---|---|---|
| `sonar-token` | Secret text | SonarQube authentication |
| `dockerhub-creds` | Username/password | Docker Hub login |
| `aws-region` | Optional string | AWS region, e.g. `ap-south-1` |

Configure the SonarQube installation name as `sonar-server`. Configure NodeJS tool name as `node24` (or update the `Jenkinsfile` to match your installation).

**AWS authentication:** Prefer an EC2 instance profile / IAM role or an approved workload identity over storing long-lived AWS access keys in Jenkins. Grant only the permissions the pipeline needs. The Jenkins agent must be authorized in the EKS cluster access configuration.

## Before running the pipeline

1. Add your Netflix Clone application source code to the repository.
2. Add and test your application `Dockerfile`.
3. Confirm the application listens on the port exposed by the Docker image. Update `kubernetes/service.yaml` if required.
4. Update the image name in the Jenkinsfile and Kubernetes deployment manifest.
5. Set the correct AWS region and EKS cluster name in Jenkins job parameters or environment.
6. Configure the GitHub webhook to trigger the Jenkins pipeline.
7. Run the pipeline against a non-production environment first.

## Run locally

```bash
# Check the repository
./scripts/preflight.sh

# Install dependencies (requires package.json and package-lock.json)
npm ci

# Build the application (requires a build script in package.json)
npm run build

# Build the container (requires Dockerfile)
docker build -t YOUR_DOCKERHUB_USERNAME/netflix-clone:local .

# Scan the source tree
trivy fs --scanners vuln,secret,misconfig .

# Scan the built image
trivy image YOUR_DOCKERHUB_USERNAME/netflix-clone:local
```

## Deploy to Kubernetes

Update the image in `kubernetes/deployment.yaml`, then:

```bash
aws eks update-kubeconfig --region ap-south-1 --name YOUR_EKS_CLUSTER
kubectl apply -f kubernetes/
kubectl get deployments,pods,services
```

The Service manifest uses `LoadBalancer`; AWS will provision a load balancer when the cluster's networking and load-balancer controller prerequisites are satisfied.

## Monitoring

The sample Prometheus configuration is a starting point. Replace placeholder targets with reachable exporter/service endpoints and configure network access securely. Add Prometheus as a Grafana data source, then import or build dashboards.

## Security practices demonstrated

- Keep API keys, passwords, kubeconfig files, tokens, and private keys out of Git.
- Use Jenkins Credentials for pipeline secrets.
- Use IAM roles and least-privilege permissions.
- Scan source dependencies and container images.
- Pin and regularly update base images and tool versions.
- Avoid privileged containers and broad host access.
- Restrict Jenkins, SonarQube, Prometheus, and Grafana to trusted networks.
- Review scan findings and document accepted risks; do not blindly suppress vulnerabilities.

## Limitations / items to complete

- Application source code and its Dockerfile must be added by the project owner.
- Terraform files must be added from the actual tested infrastructure project; no infrastructure code was present in the supplied notes.
- Jenkins tool names, credentials IDs, cluster name, registry path, namespace, and container port must match your environment.
- The manifests are templates and should be tested in a development namespace before production use.

## Suggested GitHub repository description

`End-to-end DevSecOps CI/CD pipeline for a Netflix Clone using Jenkins, SonarQube, Trivy, Docker, AWS EKS, Kubernetes, Terraform, Prometheus and Grafana.`

## Suggested topics

`devsecops` `jenkins` `ci-cd` `aws` `eks` `terraform` `docker` `kubernetes` `sonarqube` `trivy` `prometheus` `grafana` ` netflix-clone`
