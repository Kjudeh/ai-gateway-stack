#!/usr/bin/env bash
# Refreshes pinned digests: LiteLLM (ghcr main-stable), Langfuse web/worker,
# ClickHouse, MinIO. Image-based services (langfuse/clickhouse/minio) are
# pinned in the Railway template config; this script maintains PINS.md as the
# source of truth reviewed in the weekly PR, plus the LiteLLM Dockerfile.
set -euo pipefail

hub="https://hub.docker.com/v2/repositories"

latest() { # $1=repo $2=regex
  curl -fsSL "$hub/$1/tags?page_size=100" | jq -r '.results[].name' | grep -E "$2" | sort -V | tail -1
}
digest() { curl -fsSL "$hub/$1/tags/$2" | jq -r '.digest'; }

lf=$(latest "langfuse/langfuse" '^3\.[0-9]+\.[0-9]+$')
lfw=$(latest "langfuse/langfuse-worker" '^3\.[0-9]+\.[0-9]+$')
ch=$(latest "clickhouse/clickhouse-server" '^2[0-9]\.[0-9]+$')
mi=$(curl -fsSL "$hub/minio/minio/tags?page_size=40" | jq -r '.results[].name' | grep '^RELEASE\.' | sort | tail -1)

tok=$(curl -fsSL "https://ghcr.io/token?scope=repository:berriai/litellm:pull" | jq -r '.token')
ll=$(curl -fsSI -H "Authorization: Bearer $tok" \
  -H "Accept: application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json" \
  "https://ghcr.io/v2/berriai/litellm/manifests/main-stable" | tr -d '\r' | awk -F': ' 'tolower($1)=="docker-content-digest"{print $2}')

sed -i -E "s|^FROM ghcr.io/berriai/litellm:main-stable@sha256:[a-f0-9]+|FROM ghcr.io/berriai/litellm:main-stable@${ll}|" services/litellm/Dockerfile

cat > PINS.md <<EOF
# Pinned upstream images (update Railway template config when these change)

| Service | Image |
|---|---|
| litellm | ghcr.io/berriai/litellm:main-stable@${ll} |
| langfuse-web | langfuse/langfuse:${lf}@$(digest langfuse/langfuse "$lf") |
| langfuse-worker | langfuse/langfuse-worker:${lfw}@$(digest langfuse/langfuse-worker "$lfw") |
| clickhouse | clickhouse/clickhouse-server:${ch}@$(digest clickhouse/clickhouse-server "$ch") |
| minio | minio/minio:${mi}@$(digest minio/minio "$mi") |
EOF
cat PINS.md
