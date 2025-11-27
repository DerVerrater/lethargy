#!/usr/bin/env bash

# TODO: Accept additional input for selecting git-refs and doing shallow
# checkouts.

GIT_ASKPASS=/actions/askpass.sh git clone $@
