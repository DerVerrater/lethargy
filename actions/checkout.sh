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

# Optional options get accumulated to a CMD string. This way there can be
# empty contributions from some settings.
GIT_CMD_INFIX=""

case "${INPUT_DEPTH}" in
    "") # Default to a depth of 1
        GIT_CMD_INFIX+="--depth 1";;
    "0") # Append nothing when asked to get a full clone.
        GIT_CMD_INFIX+="";;
    *) # For all other numbers, pass through as-is (Git will handle bad values)
        GIT_CMD_INFIX+="--depth ${INPUT_DEPTH}";;
esac

GIT_ASKPASS=/actions/lib/askpass.sh git clone ${GIT_CMD_INFIX} -b ${GIT_REF} "${GITHUB_SERVER_URL}"/"${GITHUB_REPOSITORY}".git
