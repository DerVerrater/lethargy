#!/usr/bin/env bash

# Dummy askpass program so Git can get the auth token provided by Gitea's
# act_runner job worker.

echo ${GITHUB_TOKEN}
