# LiteLLM proxy — pinned by digest (main-stable moves; the digest is the pin).
# Bumped only via reviewed PRs from the weekly upstream-check workflow.
# Build context is the repo root (dockerfilePath: services/litellm/Dockerfile).
FROM ghcr.io/berriai/litellm:main-stable@sha256:20b5044b619055374061a6d5b7b08754cad75aeabbf82ddf4f69cc0cf80ddaf4

COPY services/litellm/config.yaml /app/gateway-config.yaml
EXPOSE 4000
CMD ["--port", "4000", "--config", "/app/gateway-config.yaml"]
