# 🛡️ AI-Powered DevSecOps Pipeline for Terraform on Azure
☁️ Azure | 🏗️ Terraform | 🔍 Checkov | 🤖 Azure OpenAI (`gpt-4o`) | 🚀 GitHub Actions

Automated Infrastructure-as-Code (IaC) security scanning, AI-driven remediation, and Zero-Trust deployment to Microsoft Azure using Terraform, Checkov, Azure OpenAI, and GitHub Actions. Every Pull Request is automatically scanned for cloud misconfigurations—blocking insecure changes before deployment and posting copy-pasteable HCL fixes directly onto the PR—while clean merges to `main` deploy automatically via OIDC.

### 🎥 Watch Me Complete This Lab Here!
<!-- Paste your Loom walkthrough URL below -->


---

## 📌 Overview

Modern cloud teams need automated guardrails that catch security misconfigurations *before* infrastructure reaches Azure, without slowing down developer velocity. This project builds an end-to-end **Shift-Left DevSecOps** workflow around Terraform, Checkov static analysis, and Azure OpenAI (`gpt-4o`).

**Project Goals:**
- Provision Azure infrastructure (Resource Group, Storage Account, Key Vault, and Azure OpenAI Cognitive Services) with Terraform
- Enforce automated static security scanning on every Push and Pull Request using **Checkov**
- Upload **SARIF** vulnerability reports directly into the **GitHub Security → Code Scanning** tab
- Trigger an **Azure OpenAI (`gpt-4o`)** remediation bot on failed Pull Requests to post actionable HCL fixes
- Authenticate to Azure passwordlessly using **Microsoft Entra ID OpenID Connect (OIDC)** federation on `main` branch merges

---

## 🏗️ Repository Architecture

![Architecture Diagram](assets/architecture.png)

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
