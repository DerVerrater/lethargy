#!/usr/bin/env bash

# Check that all values are non-empty before expanding them into the template.

if [ -z "${INPUT_TYPES}" ]; then
    echo "No types specified! Add one or both of \"deb\" and \"deb-src\" to \"types:\"" 1>&2
    exit 1;
fi

if [ -z "${INPUT_URIS}" ]; then
    echo "No URIs specified! Add an address in the \"uris:\" key." 1>&2
    exit 2;
fi

if [ -z "${INPUT_SUITES}" ]; then
    echo "No suites specified! Add a suite (or distro codename) to the \"suites:\" key." 1>&2
    exit 3;
fi

if [ -z "${INPUT_COMPONENTS}" ]; then
    echo "No components specified! Add a component to the \"components:\" key." 1>&2
    exit 4;
fi

if [ -z "${INPUT_SIGNED_BY}" ]; then
    echo "No archive validation key! Add a PGP public-key to the \"signed_by:\" key." 1>&2
    exit 5;
fi

# Store the key in a file to be referenced by the apt source
echo "${INPUT_SIGNED_BY}" > /etc/apt/keyrings/custom.asc

cat > /etc/apt/sources.list.d/custom.sources << EOF
Types: ${INPUT_TYPES}
URIs: ${INPUT_URIS}
Suites: ${INPUT_SUITES}
Components: ${INPUT_COMPONENTS}
Signed-By: /etc/apt/keyrings/custom.asc
EOF
