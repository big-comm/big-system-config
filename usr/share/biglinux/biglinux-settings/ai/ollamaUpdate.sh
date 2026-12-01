#!/bin/bash

# Action script: updates installed Ollama variants to the latest version
# available in the Arch repositories. A failure prints its reason for the user
# on stdout, so the root helper's output goes to stderr.

export TEXTDOMAINDIR="/usr/share/locale"
export TEXTDOMAIN=biglinux-settings

if [ "$1" == "run" ]; then
  # Every variant depends on the ollama package
  if ! pacman -Q ollama &>/dev/null; then
    gettext "No Ollama packages are installed. Enable an Ollama variant first."
    echo
    exit 1
  fi
  pkexec /usr/share/biglinux/biglinux-settings/ai/ollamaUpdateRun.sh >&2
  exit $?
fi
