#!/usr/bin/env bash

# This is a utility for getting the file names of all Debian binary files
# (the .deb files) produced by the packages

set -e

# Debhelper can read the debian/control file to get all binary packages for
# the source package.
PKG_NAMES=($(dh_listpackages))
PKG_VERSION="$(dpkg-parsechangelog --show-field Version)"
PKG_ARCH="$(dpkg --print-architecture)"
package_files=($(
for PKG in ${PKG_NAMES[@]}; do
    echo ${PKG}_${PKG_VERSION}_${PKG_ARCH}.deb
    echo ${PKG}-dbgsym_${PKG_VERSION}_${PKG_ARCH}.deb
done
))

# Print to standard out for the Actions page to show what we found.
echo "debs=${package_files[@]}"
# and then to the output var so the next step can use it.
echo "debs=${package_files[@]}" >> "${GITHUB_OUTPUT}"
