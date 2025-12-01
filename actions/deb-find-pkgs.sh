#!/usr/bin/env bash

# This is a utility for getting the file names of all Debian binary files
# (the .deb files) produced by the packages

set -e

# Debhelper can read the debian/control file to get all binary packages for
# the source package.
PKG_NAMES_ARCH=($(dh_listpackages -a))
PKG_NAMES_INDEP=($(dh_listpackages -i))
PKG_VERSION="$(dpkg-parsechangelog --show-field Version)"
PKG_UPSTREAM_VERSION="$(echo ${PKG_VERSION} | sed -e 's/-[^-]*$//')"
PKG_ARCH="$(dpkg --print-architecture)"

package_files=()

# Assumptions:
# 1. host arch is target arch (no cross-compilation support right now)
# 2. Repo is cloned to `${GITHUB_WORKSPACE}/<repo name>`
# 3. Packages are left in the parent directory of the repo
for pkg in ${PKG_NAMES_ARCH[@]}; do
    package_files+=("${GITHUB_WORKSPACE}"/${pkg}_${PKG_VERSION}_${PKG_ARCH}.deb)
done

for pkg in ${PKG_NAMES_INDEP[@]}; do
    package_files+=("${GITHUB_WORKSPACE}"/${pkg}_${PKG_VERSION}_all.deb)
done

# Print to standard out for the Actions page to show what we found.
echo "debs=${package_files[@]}"
echo "deb_version_upstream=${PKG_UPSTREAM_VERSION}"

# and then to the output var so the next step can use it.
echo "debs=${package_files[@]}" >> "${GITHUB_OUTPUT}"
echo "deb_version_upstream=${PKG_UPSTREAM_VERSION}" >> "${GITHUB_OUTPUT}"
