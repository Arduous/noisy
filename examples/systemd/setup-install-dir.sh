#!/usr/bin/env bash
# Prepare /opt/noisy for the noisy systemd unit (run with sudo).
set -euo pipefail

NOISY_USER=noisy
INSTALL_DIR=/opt/noisy
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MIN_PYTHON_VERSION=3.11

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

if ! command -v python3 >/dev/null; then
  echo "python3 is required (Python ${MIN_PYTHON_VERSION}+)" >&2
  exit 1
fi

if ! python3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)"; then
  echo "Python ${MIN_PYTHON_VERSION}+ is required (found $(python3 --version))" >&2
  exit 1
fi

if systemctl is-active --quiet noisy.service 2>/dev/null; then
  systemctl stop noisy.service
fi

if ! id -u "${NOISY_USER}" >/dev/null 2>&1; then
  useradd --system --home-dir "${INSTALL_DIR}" --shell /usr/sbin/nologin "${NOISY_USER}"
fi

install -d -o "${NOISY_USER}" -g "${NOISY_USER}" -m 0750 "${INSTALL_DIR}"

if [[ -d "${INSTALL_DIR}/.venv" ]]; then
  find "${INSTALL_DIR}" -mindepth 1 -maxdepth 1 ! -name '.venv' -exec rm -rf {} +
else
  rm -rf "${INSTALL_DIR:?}"/*
fi

tar -C "${SOURCE_DIR}" \
  --exclude='.git' \
  --exclude='__pycache__' \
  --exclude='.venv' \
  -cf - . | tar -C "${INSTALL_DIR}" -xf -

if [[ ! -d "${INSTALL_DIR}/.venv" ]]; then
  python3 -m venv "${INSTALL_DIR}/.venv"
fi

"${INSTALL_DIR}/.venv/bin/pip" install -r "${INSTALL_DIR}/requirements.txt"
chown -R "${NOISY_USER}:${NOISY_USER}" "${INSTALL_DIR}"

echo "Installed to ${INSTALL_DIR}. Next: install the unit (make install-systemd-service)."