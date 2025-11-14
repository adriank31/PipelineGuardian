# PipelineGuardian 2.0 – End‑to‑End DevSecOps & Supply‑Chain Security Platform

PipelineGuardian 2.0 is an advanced DevSecOps platform that integrates comprehensive security checks into your software delivery pipeline. It automates security scanning and policy enforcement across source code, container build processes, infrastructure as code, supply chain components, and runtime checks.

## Features

- **Source‑level security:** Static analysis using Bandit, secret scanning with Gitleaks, dependency and SCA scanning via Trivy, plus linting and formatting checks to enforce best practices.
- **Supply‑chain security:** Builds a container image from the application, generates a Software Bill of Materials (SBOM) using CycloneDX, validates the use of approved base images, enforces non‑root execution, scans the resulting image for vulnerabilities, and performs artifact integrity checks via checksums or signatures.
- **IaC & cloud security:** Contains Terraform configuration with intentional misconfigurations to demonstrate scanning with Checkov and tfsec. An example IAM policy is included to illustrate cloud permission auditing.
- **Runtime security (simulated):** Provides a shell script that performs runtime checks on a deployed container, flagging dangerous configurations such as running as the root user, running in privileged mode, or exposing secrets via environment variables.
- **Policies‑as‑code:** Defines YAML policy files that specify acceptable thresholds for findings and configuration values. The CI pipeline reads these policies and gates the build if thresholds are exceeded.
- **Reporting:** Security scan results are stored in the `reports/` directory as JSON or Markdown to enable consumption by other tooling or dashboards.
- **CI/CD:** A GitHub Actions workflow executes the entire security pipeline on every push or pull request. It installs the necessary tools, runs each scanner, evaluates the results against the defined policies, and uploads the reports as workflow artifacts. The build fails if policy thresholds are not met.

## How to Run Locally

PipelineGuardian 2.0 can be used as a stand‑alone demo. To run the sample Flask app locally and explore the security tooling:

```bash
# Clone the repository
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install -r app/requirements.txt

# Start the Flask app
python app/app.py
```

The API will be available at `http://127.0.0.1:5000/`. A `GET /` request returns service information, and a `POST /echo` request returns the JSON payload you send.

### Security Tools Usage

You can invoke the security tools manually from the repository root:

```bash
# Run Bandit (static analysis)
bandit -r app

# Run Gitleaks (secret scanning)
gitleaks detect --source .

# Build the container image and scan it
docker build -t pipelineguardian-app ./app
trivy image pipelineguardian-app

# Generate a CycloneDX SBOM for the image
chmod +x scripts/generate_sbom.sh
./scripts/generate_sbom.sh

# Scan the filesystem for vulnerabilities
trivy fs .

# Scan Terraform (IaC) configuration
checkov -d iac
tfsec iac

# Run the runtime security check (inside a running container)
chmod +x scripts/runtime_security_check.sh
./scripts/runtime_security_check.sh || true

# Compute artifact checksums
chmod +x scripts/verify_artifact.sh
./scripts/verify_artifact.sh
```

## Continuous Integration Pipeline

The GitHub Actions workflow defined in `.github/workflows/pipelineguardian.yml` executes the full security pipeline on push and pull‑request events. It performs the following steps:

1. Checks out the repository and sets up Python 3.12.
2. Installs dependencies and security tooling (Bandit, Gitleaks, Trivy, Checkov, tfsec, CycloneDX BOM generator, PyYAML, etc.).
3. Runs each scanner: Bandit, Gitleaks, Trivy file‑system scan, Docker image build, SBOM generation, Trivy image scan, Checkov and tfsec for IaC, and a runtime security check script.
4. Evaluates the results against the YAML policies defined in the `policies/` directory. If thresholds are exceeded (e.g. high‑severity SAST findings or critical container vulnerabilities), the job fails.
5. Uploads generated reports from the `reports/` directory as build artifacts for later review.

This workflow demonstrates how to integrate automated security checks and policy enforcement into a modern DevSecOps pipeline.
