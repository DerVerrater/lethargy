#!/usr/bin/env bash

# Dummy askpass program so Git can get the auth token provided by Gitea's
# act_runner job worker.

# TODO: See if this var can be the same as GitHub Actions' default.
# Then we don't have to document and convey this info as carefully because the
# user's expectations will Just Work :TM:
echo ${RELEASE_KEY_GITEA}
