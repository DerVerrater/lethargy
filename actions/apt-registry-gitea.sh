#!/usr/bin/env bash

# Uploads one or more files to a Debian package registry built into Gitea.

if [ -z "${INPUT_PKGS}" ]; then
    echo "Empty package list. Can't upload nothing!" 1>&2
    exit 1
fi

if [ -z "${INPUT_SUITE}" ]; then
    echo "Missing Debian suite (e.g. \"bookworm\", \"trixie\")" 1>&2
    exit 2
fi

if [ -z "${INPUT_COMPONENTS}" ]; then
    echo "Missing Debian component (you probably want \"main\")" 1>&2
    exit 3
fi

if [ -z "${INPUT_ARCHIVE_TOKEN}" ]; then
    echo "Missing archive token. This task needs an auth token to publish to the apt registry." 1>&2
    exit 4
fi

# Use the forge's URL unless another Gitea server has been named.
ARCHIVE_URL=${GITHUB_SERVER_URL}
if [ -n "${INPUT_GITEA_ARCHIVE_URL}" ]; then
    ARCHIVE_URL="${INPUT_GITEA_ARCHIVE_URL}"
fi

# Use the repo's owner as the archive owner, unless specified.
ARCHIVE_OWNER=${GITHUB_REPOSITORY_OWNER}
if [ -n "${INPUT_GITEA_ARCHIVE_OWNER}" ]; then
    ARCHIVE_OWNER="${INPUT_GITEA_ARCHIVE_OWNER}"
fi

set -e

for file in ${INPUT_PKGS[@]}; do
    echo '->>' Uploading file "$file"
    curl -H "Authorization: token ${INPUT_ARCHIVE_TOKEN}" \
        --upload-file "${file}" \
        ${ARCHIVE_URL}/api/packages/${ARCHIVE_OWNER}/debian/pool/${INPUT_SUITE}/${INPUT_COMPONENTS}/upload
done

echo "Done"