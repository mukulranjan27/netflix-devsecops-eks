# Implementation notes

This document summarizes the workflow described in the supplied project notes. It is not a claim that every stage has been independently executed from this repository.

## Pipeline flow

Developer → GitHub → Jenkins CI/CD

Jenkins pipeline stages described in the project:
- Checkout source from GitHub
- SonarQube static code analysis and quality gate
- Install Node.js dependencies
- Trivy filesystem scan
- Docker build and push to a container registry
- Trivy container image scan
- Deploy a container for a VM-based test
- Deploy Kubernetes manifests to an AWS EKS cluster

## Infrastructure and operations described

- Ubuntu EC2 instances for Jenkins and monitoring services
- Terraform used to provision AWS EKS
- AWS CLI and kubectl used to connect to the cluster
- Prometheus and Node Exporter for metrics collection
- Grafana for dashboards
- Jenkins Prometheus plugin for pipeline metrics
- Jenkins Email Extension for build notifications

## Important implementation distinction

The supplied notes mention OWASP Dependency-Check and OWASP ZAP as security options, but the visible pipeline examples primarily show SonarQube, npm installation, Trivy filesystem scanning, Trivy image scanning, Docker publishing, and Kubernetes deployment. Add and configure Dependency-Check or ZAP as explicit pipeline stages if you have implemented and tested them.
