#!/usr/bin/env bash

if [ -z ${GITHUB_SERVER_URL} ]; then
    echo "Missing GitHub/Gitea server URL -- empty GITHUB_REPOSITORY env var" 1>&2
    exit 1
fi

if [ -z ${GITHUB_REPOSITORY} ]; then
    echo "Missing repository name -- empty GITHUB_REPOSITORY env var" 1>&2
    exit 2
fi

# Use workflow variable "github.ref_name" as default git-ref, but replace with
# input argument if specified.
if [ -z ${GITHUB_REF_NAME} ]; then
    echo "Missing git-ref name -- empty GITHUB_REF_NAME env var" 1>&2
    exit 3
fi
GIT_REF=${GITHUB_REF_NAME}

if [ ! -z ${INPUT_REF} ]; then
    GIT_REF=${INPUT_REF}
fi

GIT_ASKPASS=/actions/askpass.sh git clone --depth 1 -b ${GIT_REF} "${GITHUB_SERVER_URL}"/"${GITHUB_REPOSITORY}".git
