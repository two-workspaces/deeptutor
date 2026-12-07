#!/bin/bash
# Railway entrypoint for DeepTutor. Runs as root before the upstream entrypoint.
#
# Upstream ships with sign-in turned off, and with it on but no admin defined, the
# first person to open /register becomes the admin. So on the first boot this
# writes data/user/settings/auth.json with sign-in enabled and an admin made from
# ADMIN_USERNAME / ADMIN_PASSWORD; self-registration is then closed (upstream only
# allows it while no account exists) and the admin adds people in the app.
# Anything wrong shows a notice page on $PORT instead of a crash loop.
set -u
DATA=/app/data
SETTINGS="$DATA/user/settings"
AUTH="$SETTINGS/auth.json"
export PORT="${PORT:-3782}"
notice() { echo "railway: $1" >&2; exec python3 /railway/railway-notice.py "$1"; }

# Railway ignores the image's volumes: without a volume at /app/data every redeploy
# would wipe accounts, provider keys and knowledge bases.
if [ -n "${RAILWAY_ENVIRONMENT:-}" ] && ! mountpoint -q "$DATA"; then
  notice "No volume is mounted at /app/data. Add a volume to this service with mount path /app/data and redeploy: DeepTutor keeps its accounts, provider keys and knowledge bases there."
fi

# The web app must listen on the port Railway routes to.
case "$PORT" in ''|*[!0-9]*) notice "PORT must be a number (3782 by default). It is \"$PORT\"." ;; esac

if [ ! -s "$AUTH" ] || ! python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if d.get("enabled") and d.get("password_hash") else 1)' "$AUTH" 2>/dev/null; then
  ADMIN_USERNAME="${ADMIN_USERNAME:-admin}"
  if ! printf '%s' "$ADMIN_USERNAME" | grep -Eq '^[A-Za-z0-9_.-]{3,32}$'; then
    notice "ADMIN_USERNAME must be 3 to 32 letters, digits, dots, dashes or underscores. It is \"$ADMIN_USERNAME\"."
  fi
  ADMIN_PASSWORD="${ADMIN_PASSWORD:-}"
  if [ "${#ADMIN_PASSWORD}" -lt 12 ]; then
    notice "ADMIN_PASSWORD must be at least 12 characters. Set it in the service's Variables tab (the template generates one) and redeploy. Nothing has been created yet, so nobody can sign in."
  fi
  mkdir -p "$SETTINGS"
  # cookie_secure: Railway serves the app over https only, so the session cookie
  # is never sent over plain http.
  ADMIN_USERNAME="$ADMIN_USERNAME" ADMIN_PASSWORD="$ADMIN_PASSWORD" python3 - "$AUTH" <<'PY' || notice "Writing the admin account failed; the deploy logs show why."
import json, os, sys, bcrypt
path = sys.argv[1]
try:
    current = json.load(open(path))
except Exception:
    current = {}
current.update({
    "version": 1,
    "enabled": True,
    "username": os.environ["ADMIN_USERNAME"],
    "password_hash": bcrypt.hashpw(os.environ["ADMIN_PASSWORD"].encode(), bcrypt.gensalt()).decode(),
    "token_expire_hours": current.get("token_expire_hours", 24),
    "cookie_secure": True,
    "private_login_hosts": current.get("private_login_hosts", []),
})
tmp = path + ".tmp"
with open(tmp, "w") as f:
    json.dump(current, f, indent=2)
os.chmod(tmp, 0o600)
os.replace(tmp, path)
PY
  echo "railway: first boot: sign-in enabled, admin \"$ADMIN_USERNAME\" created from ADMIN_PASSWORD"
fi

# The variables only seed the first boot; from here on accounts live on the volume.
unset ADMIN_PASSWORD
exec /bin/bash /app/entrypoint.sh "$@"
