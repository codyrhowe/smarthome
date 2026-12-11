# Secrets Directory

This directory is intended for local-only sensitive files (SSH keys, Podman secret source files, TLS certificates, `.env` overrides, or SOPS/age keys).

**All files in this directory except `README.md` and `.gitkeep` are ignored by Git.**

## Recommended Practices

- Prefer **Podman Secrets** (`podman secret create <name> <file>`) on the Debian host and reference them inside Quadlets via `Secret=<name>,type=env,target=<ENV_VAR>`.
- Keep sanitized `*.example` templates alongside each service so anyone (or an AI assistant) knows which variables are required without exposing actual credentials.
- For Home Assistant long-lived access tokens used by MCP servers, create a dedicated token per client/service so it can be revoked independently.
