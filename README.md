# 🛡️ AI-Powered DevSecOps Pipeline for Terraform on Azure
 
![Azure](https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-844FBA?logo=terraform&logoColor=white)
![Checkov](https://img.shields.io/badge/Checkov-Security%20Scan-5C4EE5)
![Azure OpenAI](https://img.shields.io/badge/Azure%20OpenAI-gpt--4o-412991?logo=openai&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)
 
Automated Infrastructure-as-Code (IaC) security scanning, AI-driven remediation, and Zero-Trust deployment to Microsoft Azure using **Terraform**, **Checkov**, **Azure OpenAI**, and **GitHub Actions**.
 
Every Pull Request is scanned for cloud misconfigurations. Insecure changes are blocked before deployment, and copy-pasteable HCL fixes are posted directly on the PR. Clean merges to `main` deploy automatically via **OIDC**, with no stored credentials.
 
### 🎥 Watch Me Complete This Lab Here!
<!-- Paste your Loom walkthrough URL below -->
 
---
 
## 📌 Overview
 
Modern cloud teams need automated guardrails that catch security misconfigurations *before* infrastructure reaches Azure, without slowing down developer velocity. This project builds an end-to-end **Shift-Left DevSecOps** workflow around Terraform, Checkov static analysis, and Azure OpenAI (`gpt-4o`).
 
**Project Goals**
 
- Provision Azure infrastructure (Resource Group, Storage Account, Key Vault, and Azure OpenAI Cognitive Services) with Terraform
- Enforce automated static security scanning on every Push and Pull Request using **Checkov**
- Upload **SARIF** vulnerability reports directly into the **GitHub Security → Code Scanning** tab
- Trigger an **Azure OpenAI (`gpt-4o`)** remediation bot on failed Pull Requests to post actionable HCL fixes
- Authenticate to Azure passwordlessly using **Microsoft Entra ID OpenID Connect (OIDC)** federation on `main` branch merges
 
---
 
## 🏗️ Architecture
 
![Architecture Diagram](assets/architecture.png)
 
The same flow in Mermaid, which GitHub renders natively:
 
```mermaid
flowchart TB
    DEV["Developer<br/>Pull request or push"]
 
    subgraph GH["GitHub Actions: terraform.yml"]
        direction TB
        SCAN["1. Checkov scan<br/>IaC security scan"]
        AI["2. AI remediation<br/>Runs on failure"]
        DEPLOY["3. Terraform deploy<br/>Runs on merge to main"]
    end
 
    SEC["GitHub Security tab<br/>Code Scanning (SARIF)"]
 
    subgraph AZ["Microsoft Azure"]
        direction TB
        OIDC["Entra ID OIDC<br/>Federated, no secrets"]
        subgraph RG["Resource group"]
            direction LR
            AOAI["Azure OpenAI<br/>gpt-4o"]
            KV["Key Vault<br/>RBAC + API key secret"]
            SA["Storage account<br/>Hardened config"]
        end
        OIDC --> RG
    end
 
    DEV --> SCAN
    SCAN -- "SARIF upload" --> SEC
    SCAN -- "scan failed (PR)" --> AI
    SCAN -- "scan passed (main)" --> DEPLOY
    AI -- "HCL fix comment" --> DEV
    AI -- "calls gpt-4o" --> AOAI
    DEPLOY -- "terraform apply" --> OIDC
```
 
### Pipeline flow
 
| Stage | Trigger | What happens |
|-------|---------|--------------|
| **1. Checkov scan** | Every push and PR | Static analysis of the Terraform code. Results are uploaded as SARIF to **Security → Code Scanning**. |
| **2. AI remediation** | Failed PR scan | `scripts/remediate_ai.py` parses the Checkov JSON failures, queries Azure OpenAI (`gpt-4o`), and comments HCL fixes on the PR. |
| **3. Terraform deploy** | Merge to `main` with a clean scan | Authenticates to Azure via Entra ID OIDC and runs `terraform apply`. |
 
---
 
## 📂 Repository Structure
 
```text
Repository (terraform-sec-ai)
│
├── .github/workflows/
│     └── terraform.yml         → 3-job DevSecOps pipeline (Scan → AI Remediation → Deploy)
│
├── assets/
│     └── architecture.png      → End-to-end DevSecOps & Azure architecture diagram
│
├── scripts/
│     └── remediate_ai.py       → Parses Checkov JSON failures, queries Azure OpenAI, comments on PR
│
├── main.tf                     → Azure Resource Group & hardened Storage Account
├── ai.tf                       → Azure OpenAI (gpt-4o), RBAC Key Vault, & API key secret
├── variables.tf                → Input variables (location, resource group name)
├── providers.tf                → AzureRM & Random Terraform provider configuration
└── requirements.txt            → Python dependencies (openai, requests)
```
 
---
 
## 🧰 Tech Stack
 
| Layer | Tooling |
|-------|---------|
| Cloud | Microsoft Azure |
| IaC | Terraform (`azurerm`, `random` providers) |
| Static analysis | Checkov (SARIF + JSON output) |
| AI remediation | Azure OpenAI `gpt-4o`, Python (`openai`, `requests`) |
| CI/CD | GitHub Actions |
| Identity | Microsoft Entra ID OIDC workload identity federation |
| Secrets | Azure Key Vault (RBAC authorization) |
 
---
 
## ⚙️ Prerequisites
 
- An Azure subscription with permission to create resources and app registrations
- A GitHub repository with Actions and Code Scanning enabled
- Azure OpenAI access approved for your subscription, with `gpt-4o` quota in your target region
- [Terraform](https://developer.hashicorp.com/terraform/install) and [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) installed locally for testing
 
---
 
## 🚀 Setup
 
### 1. Configure Entra ID OIDC (passwordless deploy)
 
1. Create an **App Registration** in Microsoft Entra ID.
2. Add a **Federated credential** (scenario: *GitHub Actions deploying Azure resources*) scoped to this repository and the `main` branch.
3. Grant the app registration the roles it needs on the subscription or resource group (for example, `Contributor`, plus `User Access Administrator` if Terraform assigns Key Vault RBAC roles).
 
### 2. Add GitHub repository secrets
 
Go to **Settings → Secrets and variables → Actions** and add the values your workflow references:
 
| Secret | Description |
|--------|-------------|
| `AZURE_CLIENT_ID` | App Registration (client) ID |
| `AZURE_TENANT_ID` | Entra ID tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Target subscription ID |
 
> The AI remediation job also needs access to your Azure OpenAI endpoint and key. Match the secret or variable names to those used in `terraform.yml` and `remediate_ai.py`.
 
### 3. Run it
 
1. Create a branch and make a Terraform change.
2. Open a Pull Request. Checkov runs automatically.
3. If it fails, the AI bot comments suggested HCL fixes on the PR. Apply them and push again.
4. When the scan is clean, merge to `main` to deploy.
 
---
 
## 🔍 What Gets Scanned
 
Checkov evaluates the Terraform against cloud security best practices. Typical findings in this lab include:
 
- Storage account public access, TLS, and network rule settings
- Key Vault purge protection, soft delete, and access configuration
- Cognitive Services network and identity hardening
 
Findings appear in two places:
 
- **GitHub Security → Code Scanning** for tracked, filterable alerts
- **PR comments** for AI-generated fixes you can paste straight into your `.tf` files
 
---
 
## 🔐 Security Design
 
- **No long-lived credentials:** OIDC federation issues short-lived tokens per workflow run.
- **Shift-left enforcement:** insecure IaC is blocked at PR time, before it reaches Azure.
- **Least privilege:** Key Vault uses RBAC authorization rather than access policies.
- **Auditable findings:** SARIF in Code Scanning gives a persistent record of every detected misconfiguration.
 
---
 
## 🧹 Cleanup
 
Remove the deployed resources when you finish the lab to avoid charges, especially for Azure OpenAI:
 
```bash
terraform destroy
```
 
---
 
## 📈 Future Improvements
 
- Add a policy-as-code layer (for example, Azure Policy or OPA/Conftest)
- Add a `terraform plan` summary comment on PRs
- Add cost estimation (Infracost) to the PR workflow
- Store remediation suggestions as PR review suggestions instead of plain comments
 
---
 
## 📄 License
 
This project is licensed under the MIT License. See the `LICENSE` file for details.
 
