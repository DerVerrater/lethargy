#!/usr/bin/env bash

# A wrapper script over gt-tool, which actually performs the uploads.

gt-tool \
 -u ${INPUT_URL} \
 -o ${INPUT_OWNER} \
 -r ${INPUT_REPO} \
 upload-release \
 ${INPUT_RELEASE} \
 ${INPUT_FILES}
