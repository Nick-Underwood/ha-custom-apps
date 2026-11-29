ARG BUILD_VERSION=1.0.43
ARG BUILD_ARCH
ARG DOCKHAND_VERSION=v1.0.43

FROM fnsys/dockhand:${DOCKHAND_VERSION}

ARG BUILD_VERSION
ARG BUILD_ARCH
ARG DOCKHAND_VERSION

LABEL org.opencontainers.image.title="Dockhand"
LABEL org.opencontainers.image.description="Modern Docker management UI — HA add-on tracking fnsys/dockhand:latest"
LABEL org.opencontainers.image.version="${BUILD_VERSION}"
LABEL org.opencontainers.image.source="https://git.u-acres.com/nicholas/ha-custom-apps"
LABEL org.opencontainers.image.architecture="${BUILD_ARCH}"
LABEL org.opencontainers.image.created="2026-08-20"

# HAOS Supervisor mounts options at /data/options.json.
# Dockhand stores data under /app/data by default — remap to /data
# (persistent HAOS add-on storage) so config/DB/keys survive restarts.
ENV DATA_DIR=/data

# Pre-create data directories the upstream entrypoint expects.
RUN mkdir -p /data/db /data/uploads

EXPOSE 3000
