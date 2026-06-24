#!/bin/bash

set -euo pipefail

source .env

fail(){

 echo ""
 echo "FAILED: $1"

 exit 1
}

echo "===== Azure ====="

command -v az >/dev/null \
|| fail "Azure CLI missing"

az account show >/dev/null \
|| fail "Azure login missing"

echo "===== GitHub ====="

command -v gh >/dev/null \
|| fail "GitHub CLI missing"

gh auth status >/dev/null 2>&1 \
|| fail "GitHub login missing"

echo "===== Git ====="

command -v git >/dev/null \
|| fail "git missing"

OWNER=$(gh api user --jq .login)

echo "Owner: $OWNER"

mkdir -p .github/workflows

if [ ! -f README.md ]
then

cat > README.md << EOF2
# ${REPO_NAME}
EOF2

fi

if [ ! -f .github/workflows/deploy.yml ]
then

cat > .github/workflows/deploy.yml << EOF2
name: deploy-rg

on:

  workflow_dispatch:

permissions:

  id-token: write

  contents: read

jobs:

  deploy:

    runs-on: ubuntu-latest

    steps:

    - uses: actions/checkout@v4

    - uses: azure/login@v2

      with:

        client-id: \${{ secrets.AZURE_CLIENT_ID }}

        tenant-id: \${{ secrets.AZURE_TENANT_ID }}

        subscription-id: \${{ secrets.AZURE_SUBSCRIPTION_ID }}

    - uses: azure/cli@v2

      with:

        inlineScript: |

          az group create \
            --name ${RG_NAME} \
            --location ${LOCATION}
EOF2

fi

if [ ! -d .git ]
then

 git init

fi

if ! gh repo view ${OWNER}/${REPO_NAME} >/dev/null 2>&1
then

 gh repo create \
 ${OWNER}/${REPO_NAME} \
 --public

fi

if ! git remote get-url origin >/dev/null 2>&1
then

 git remote add origin \
 https://github.com/${OWNER}/${REPO_NAME}.git

fi

git add .

git commit -m "initial commit" || true

git branch -M ${BRANCH}

git push -u origin ${BRANCH}

echo ""
echo "STEP 1 COMPLETE"

