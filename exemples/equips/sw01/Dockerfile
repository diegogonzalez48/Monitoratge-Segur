FROM alpine:3.23
RUN apk add --no-cache net-snmp net-snmp-tools iproute2
COPY engega.sh /engega.sh
CMD ["sh", "/engega.sh"]
