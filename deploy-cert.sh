#!/bin/bash

set -euo pipefail

source .env

echo "Checking if ${CERT_DEST}/certificate.p12 expires within ${CERT_REPLACE_DAYS} days..."

let CERT_REPLACE_SECONDS=${CERT_REPLACE_DAYS}*86400

if openssl x509 -checkend "${CERT_REPLACE_SECONDS}" \
                -noout \
                -in "${CERT_DEST}/certificate.p12"
then
    echo "Exiting"
    exit 0
fi

echo "Converting PEM files in ${CERT_SOURCE} to ${CERT_DEST}/certificate.p12"

openssl pkcs12 \
    -export \
    -keypbe NONE \
    -certpbe NONE \
    -nomaciter \
    -passout pass: \
    -out "${CERT_DEST}/certificate.p12" \
    -inkey "${CERT_SOURCE}/key.pem" \
    -in "${CERT_SOURCE}/cert.pem" \
    -certfile "${CERT_SOURCE}/fullchain.pem"

echo "Changing ownership to ${CERT_OWNER}"
chown "${CERT_OWNER}:${CERT_OWNER}" "${CERT_DEST}/certificate.p12"

echo "Restarting Plex container"
docker restart plex
