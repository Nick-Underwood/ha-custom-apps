ARG BUILD_VERSION=1.0.0-2
ARG BUILD_ARCH
ARG OPENBAO_VERSION=2.6.6

FROM openbao/openbao:${OPENBAO_VERSION}

USER root

# jq reads /data/options.json; su-exec drops to the image's openbao user.
RUN apk add --no-cache jq

COPY run.sh /run.sh
RUN chmod 755 /run.sh

LABEL io.hass.version="${BUILD_VERSION}"
LABEL io.hass.type="app"
LABEL io.hass.arch="${BUILD_ARCH}"
LABEL org.opencontainers.image.title="OpenBao for Home Assistant"
LABEL org.opencontainers.image.description="Central secret manager wrapper for the upstream OpenBao container."
LABEL org.opencontainers.image.source="https://git.u-acres.com/nicholas/ha-custom-apps"
LABEL org.opencontainers.image.version="${BUILD_VERSION}"
LABEL org.opencontainers.image.base.name="openbao/openbao:${OPENBAO_VERSION}"

EXPOSE 8200
ENTRYPOINT ["/run.sh"]
CMD []
