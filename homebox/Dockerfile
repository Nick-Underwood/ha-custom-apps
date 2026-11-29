ARG BUILD_VERSION=0.27.1-1
ARG BUILD_ARCH
ARG HOMEBOX_VERSION=0.27.1

FROM ghcr.io/sysadminsmedia/homebox:${HOMEBOX_VERSION}

ARG BUILD_VERSION
ARG BUILD_ARCH
ARG HOMEBOX_VERSION

RUN apk add --no-cache jq

COPY run.sh /run.sh
RUN chmod 755 /run.sh

LABEL io.hass.version="${BUILD_VERSION}"
LABEL io.hass.type="app"
LABEL io.hass.arch="${BUILD_ARCH}"
LABEL org.opencontainers.image.title="HomeBox for Home Assistant"
LABEL org.opencontainers.image.description="Small Home Assistant app wrapper for the upstream HomeBox container."
LABEL org.opencontainers.image.source="https://git.u-acres.com/nicholas/ha-custom-apps"
LABEL org.opencontainers.image.version="${BUILD_VERSION}"
LABEL org.opencontainers.image.base.name="ghcr.io/sysadminsmedia/homebox:${HOMEBOX_VERSION}"

ENTRYPOINT ["/run.sh"]
CMD []
