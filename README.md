# Test Project

Deliberately vulnerable project for security scanning integration testing.

## Contents

| Path | Purpose | Engines |
|------|---------|---------|
| `contracts/` | Vulnerable Solidity contracts (reentrancy, access control, etc.) | SAST Web3 |
| `package.json` / `package-lock.json` | npm dependencies with known CVEs (lodash, express, axios) | SCA |
| `sbom.cdx.json` | Pre-built CycloneDX SBOM for bring-your-own-SBOM scanning | SBOM |
| `Dockerfile` | Insecure Dockerfile (root user, secrets in ENV, latest tag) | IaC, Container |
| `infra/main.tf` | Terraform with misconfigurations (public S3, open SG, hardcoded passwords) | IaC |
| `.env` / `config/secrets.js` | Hardcoded credentials (AWS, Ethereum keys, API tokens) | Secrets |

## Usage

```bash
# From compute-plane/:
make trigger-scan MSG=all-engines REPO_URL=<this-repo-url>
```
