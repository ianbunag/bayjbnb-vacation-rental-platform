#!/bin/bash
set -euo pipefail

export HOME="${HOME:-/root}"
export PATH="/usr/local/bin:$HOME/.local/bin:$PATH"
export ANSIBLE_LOG_PATH="/tmp/ansible.log"
export GIT_SSH_COMMAND="ssh -i $HOME/.ssh/id_ed25519 -o StrictHostKeyChecking=accept-new -o BatchMode=yes"

ansible-pull -U "git@github.com:ianbunag/bayjbnb-vacation-rental-platform.git" ansible-docker-user.yml
