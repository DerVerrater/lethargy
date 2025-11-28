#!/usr/bin/env bash

# TODO: Accept additional input for selecting git-refs and doing shallow
# checkouts.

if [ -z ${GITHUB_SERVER_URL} ]; then
    echo "Missing GitHub/Gitea server URL -- empty GITHUB_REPOSITORY env var" 1>&2
    exit 1
fi

if [ -z ${GITHUB_REPOSITORY} ]; then
    echo "Missing repository name -- empty GITHUB_REPOSITORY env var" 1>&2
    exit 2
fi

GIT_ASKPASS=/actions/askpass.sh git clone --depth 1 "${GITHUB_SERVER_URL}"/"${GITHUB_REPOSITORY}".git
