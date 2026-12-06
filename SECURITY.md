# Security Policy & Responsible AI Governance

**Behave** is engineered around a strict architectural separation between **AI reasoning** and **system execution**.

## Secret & Credential Hygiene

- **Never commit secrets**: `.env`, `.env.*` (except `.env.example`), `*.key`, and `projects.local.json` are excluded via `.gitignore`.
- **Keyless Azure Access**: Production deployments authenticate to Azure AI Foundry, Azure AI Search, Azure Key Vault, and Azure Container Registry using **Microsoft Entra ID / User-Assigned Managed Identity** and **GitHub Actions OIDC**—no long-lived cloud passwords or API keys are stored in the repository.
- **Automatic Redaction**: `backend/domain.py` (`redact()`) strips private keys, bearer tokens, API keys (`sk-`, `ghp_`, `github_pat_`, `AKIA`), JWTs, and URL-embedded credentials before persistence, tool output return, or AI model transmission.

## Built-in Security Controls

1. **Read-Only Agent Tools**: All 13 investigation tools (`backend/investigation_tools.py`) are strictly read-only and scoped per agent role via least-privilege allow-lists (`ROLE_TOOLS` in `backend/tool_gateway.py`).
2. **Four Human Gates + Separation of Duties**: The person who initiates an agent mission is prevented from approving its fix (`requestedById != approvedById`).
3. **Zero-Trust Tool Gateway**: Outbound actions (`sandbox.apply_configuration`, `github.open_pull_request`) re-verify stored database approvals, separation of duties, target policies, and SHA-256 payload fingerprints, and execute **at most once per approval**.
4. **Data Classification Guard**: `authorize_model_context()` (`backend/data_governance.py`) prevents `Restricted` data from leaving the workspace boundary to any AI provider.
5. **Safe Archive Inspection**: Uploaded project ZIPs (`backend/task_inputs.py`) are inspected in memory without unpacking to disk, rejecting path traversal, symlinks, encrypted archives, and zip bombs.
6. **Prompt Injection Boundary**: All tickets, logs, and source files are explicitly passed to models as untrusted data.

## Reporting a Vulnerability

If you discover a security vulnerability or credential issue in this repository, please contact the repository owner **K S Rakul** (`ksrakul@gmail.com`) privately rather than opening a public issue with sensitive details.
