#!/usr/bin/env bash

set -Eeuf -o pipefail

log() {
  printf "%s\n" "$*" >&2
}

err() {
  log "err: $*"
  exit 1
}

usage() {
  printf 'systemd-service-env.sh :: Enters an environment somewhat like that of a specified systemd service.
USAGE: systemd-service-env.sh SERVICE-NAME
'
}

main() {
  if [[ "${EUID}" -ne 0 ]]; then
    sudo "$0" "$@"
    exit $?
  fi

  case "${1:-}" in
    "")
      usage
      exit 1
      ;;
    -h)
      usage
      exit 0
      ;;
    *)
      :
      local service=${1}
      ;;
  esac

  if ! systemctl is-active --quiet "${service}"; then
    err "service must be running"
  fi

  local pid=$(systemctl show --property MainPID --value "${service}")
  local environment
  mapfile -t -d $'\0' environment < /proc/"${pid}"/environ

  systemd-analyze unit-shell "${service}" env -i "${environment[@]}" /run/current-system/sw/bin/bash --norc --noprofile
}
main "$@"
