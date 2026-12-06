## Summary
Describe what this PR changes and why.

## Security & Governance Checklist
- [ ] No secrets, API keys, tokens, or `.env` files are included in this PR.
- [ ] All agent tools remain strictly read-only and least-privilege scoped.
- [ ] Any external mutation routes through `ToolGateway` with approval + SHA-256 verification.
- [ ] Backend tests (`pytest`), typecheck (`npm run typecheck`), and lint (`npm run lint`) pass.
