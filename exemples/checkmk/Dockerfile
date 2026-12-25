# srv02: un servidor amb l'agent de Checkmk, que es baixa del mateix Checkmk.
FROM ubuntu:26.04
RUN apt-get update -q && apt-get install -y -q --no-install-recommends curl socat iproute2 procps ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY engega.sh /engega.sh
CMD ["bash", "/engega.sh"]
