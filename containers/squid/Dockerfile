FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install --yes --no-install-recommends squid squidclient ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY config/squid/squid.conf /etc/squid/squid.conf

EXPOSE 3128

USER proxy

CMD ["squid", "--foreground", "-f", "/etc/squid/squid.conf"]
