#!/usr/bin/env bash
set -euo pipefail

TOKEN="${GYAZO_ACCESS_TOKEN:-}"
TOKEN_FILE="${HOME}/.config/gyazo/token"

if [[ -z "${TOKEN}" && -f "${TOKEN_FILE}" ]]; then
  TOKEN="$(tr -d '\r\n' < "${TOKEN_FILE}")"
fi

if [[ -z "${TOKEN}" ]]; then
  echo "ERROR: Set GYAZO_ACCESS_TOKEN or create ${TOKEN_FILE}" >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is required" >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  echo "ERROR: No image paths were provided." >&2
  exit 1
fi

parse_url() {
  local payload="$1"
  local parsed=""

  if command -v python3 >/dev/null 2>&1; then
    parsed="$(printf '%s' "${payload}" | python3 -c 'import json,sys; print((json.load(sys.stdin).get("url") or "").strip())' 2>/dev/null || true)"
  fi

  if [[ -z "${parsed}" ]]; then
    parsed="$(printf '%s' "${payload}" | tr -d '\n' | sed -n 's/.*"url"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
  fi

  printf '%s' "${parsed}"
}

upload_one() {
  local image_path="$1"

  if [[ ! -f "${image_path}" ]]; then
    echo "ERROR: File not found: ${image_path}" >&2
    return 1
  fi

  local response
  response="$(curl --silent --show-error --fail-with-body \
    -X POST "https://upload.gyazo.com/api/upload" \
    -H "Authorization: Bearer ${TOKEN}" \
    -F "imagedata=@${image_path}")" || {
      echo "ERROR: Upload failed for ${image_path}" >&2
      return 1
    }

  local url
  url="$(parse_url "${response}")"

  if [[ -z "${url}" ]]; then
    echo "ERROR: Could not parse url from response for ${image_path}" >&2
    echo "Response: ${response}" >&2
    return 1
  fi

  printf '%s\n' "${url}"
}

exit_code=0
for image_path in "$@"; do
  if ! upload_one "${image_path}"; then
    exit_code=1
  fi
done

exit "${exit_code}"
