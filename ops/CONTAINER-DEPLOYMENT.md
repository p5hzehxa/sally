# Sally container deployment readiness

## Runtime shape
- Run Sally as a container based on the repository's existing GLEIF KERI base image.
- Do not deploy this service to Cloudflare Pages. Pages is used only for the separate documentation preview.
- Persist `/var/lib/sally`; it contains the KERI keystore/database and must survive container replacement.
- The container listens in direct mode on TCP 9723 and exposes the existing `/health` endpoint.

## Required runtime configuration
Set these values in the hosting provider's secret/environment manager; never commit their values:
- `SALLY_WEBHOOK_URL`: HTTPS destination for issuance/revocation notifications.
- `SALLY_AUTHORITY_ID`: configured authority AID/alias expected by Sally.
- `SALLY_PASSCODE`: optional KERI keystore passcode; if used, store it as a secret and keep the persistent volume backed up.
- `SALLY_ALIAS`, `SALLY_NAME`, `SALLY_HTTP_PORT`, `SALLY_LOG_LEVEL`: optional non-secret settings.

The entrypoint rejects missing required values, non-numeric/out-of-range ports, and non-HTTPS webhooks. HTTP is accepted only for localhost tests when `SALLY_ALLOW_INSECURE_WEBHOOK=true`.

## Before any public deployment
1. Confirm the webhook endpoint is owned/controlled by the operator, uses HTTPS, authenticates inbound Sally notifications, and has a documented retry/idempotency strategy.
2. Confirm the authority AID/alias is the intended one; do not copy a sample identifier from documentation.
3. Confirm the KERI config and inception files are the intended deployment configuration, not merely repository examples.
4. Create and test a persistent encrypted backup/restore procedure for `/var/lib/sally`.
5. Restrict inbound access to the required credential-presenter network/clients; do not expose the service broadly by default.
6. Review current dependency/base-image compatibility and run the repository test suite in Linux x86_64.
7. Obtain explicit approval for the hosting provider, plan, recurring cost, region, and public exposure before provisioning.

## Local image smoke test
Build with `docker build -t sally:readiness .`. Starting the container without required runtime variables must exit with code 64 before opening a port. A successful image build is not proof that credential verification is configured correctly.

## Current status
This branch adds container startup validation and deployment documentation only. It does not contain production credentials, does not change existing services, and does not provision or publish a public runtime.
