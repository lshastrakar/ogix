#!/bin/bash

HOST=$1

  if [ -z "$HOST" ]; then
    echo "Usage: $0 <host>"
    echo "Example: $0 develop.eam.ogintegration.us"
    exit 1
  fi

sudo npx ng serve \
    --host="$HOST" \
    --port=443 \
    --ssl \
    --ssl-cert="$HOME/pem-keys/_wildcard.eam.ogintegration.us.pem" \
    --ssl-key="$HOME/pem-keys/_wildcard.eam.ogintegration.us-key.pem"

