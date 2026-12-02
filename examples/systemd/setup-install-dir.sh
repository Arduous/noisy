#!/usr/bin/env bash
# Prepare /opt/noisy for the noisy systemd unit (run with sudo).
set -euo pipefail

NOISY_USER=noisy
INSTALL_DIR=/opt/noisy
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

if ! id -u "${NOISY_USER}" >/dev/null 2>&1; then
  useradd --system --home-dir "${INSTALL_DIR}" --shell /usr/sbin/nologin "${NOISY_USER}"
fi

install -d -o "${NOISY_USER}" -g "${NOISY_USER}" -m 0750 "${INSTALL_DIR}"

tar -C "${SOURCE_DIR}" \
  --exclude='.git' \
  --exclude='__pycache__' \
  --exclude='.venv' \
  -cf - . | tar -C "${INSTALL_DIR}" -xf -

if ! command -v python3 >/dev/null; then
  echo "python3 is required (Python 3.11+)" >&2
  exit 1
fi

python3 -m venv "${INSTALL_DIR}/.venv"
"${INSTALL_DIR}/.venv/bin/pip" install --upgrade pip
"${INSTALL_DIR}/.venv/bin/pip" install -r "${INSTALL_DIR}/requirements.txt"
chown -R "${NOISY_USER}:${NOISY_USER}" "${INSTALL_DIR}"

echo "Installed to ${INSTALL_DIR}. Next: install the unit (make install-systemd-service)."