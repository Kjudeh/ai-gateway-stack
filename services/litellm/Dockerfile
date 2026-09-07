# LiteLLM proxy — pinned by digest (main-stable moves; the digest is the pin).
# Bumped only via reviewed PRs from the weekly upstream-check workflow.
# Build context is the repo root (dockerfilePath: services/litellm/Dockerfile).
FROM ghcr.io/berriai/litellm:main-stable@sha256:c8756e7b9a61fe45df2ccb5b781d388c3b2f3a21ef9e4956630caef20f9f03aa

COPY services/litellm/config.yaml /app/gateway-config.yaml
EXPOSE 4000
CMD ["--port", "4000", "--config", "/app/gateway-config.yaml"]
