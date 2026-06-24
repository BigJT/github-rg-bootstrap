#!/bin/bash

set -euo pipefail

source .env

gh workflow run deploy-rg

echo ""

echo "Waiting..."

sleep 30

if az group exists \
--name ${RG_NAME}
then

 echo "SUCCESS"

else

 echo "FAILED"

 exit 1

fi

