#!/bin/sh
# Mock php, sed, and supervisord, then run start-panel.sh.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/bin" "$tmp/nginx" "$tmp/app"

cat > "$tmp/bin/php" << 'EOF'
#!/bin/sh
echo "$@" >> "$(dirname "$0")/../php.args"
if echo "$@" | grep -q 'User::count'; then
  # Real tinker prints the marker only when the class resolves.
  echo "$@" | grep -q 'Pterodactyl\\Models\\User::count' || { echo 'Class "App\Models\User" not found.'; exit 1; }
  count=$(cat "$(dirname "$0")/../user.count")
  [ -z "$count" ] || printf 'Psy Shell v0.12\nusers=%s\n' "$count"
  exit 0
fi
if echo "$@" | grep -q 'p:user:make'; then
  echo "created"
  exit 0
fi
exit 0
EOF

cat > "$tmp/bin/sed" << EOF
#!/bin/sh
printf 'listen 8080;\n' > "\$3"
EOF

cat > "$tmp/bin/supervisord" << 'EOF'
#!/bin/sh
echo "supervisord $*" > "$(dirname "$0")/../supervisord.ran"
exit 0
EOF
chmod +x "$tmp/bin/php" "$tmp/bin/sed" "$tmp/bin/supervisord"

/usr/bin/sed \
  -e "s#cd /app#cd $tmp/app#" \
  -e "s#/etc/nginx/http.d/panel.conf#$tmp/nginx/panel.conf#" \
  "$root/start-panel.sh" > "$tmp/start.sh"
chmod +x "$tmp/start.sh"

fail=0
assert() {
  msg=$1
  shift
  if ! "$@"; then
    echo "FAIL $msg" >&2
    fail=1
  else
    echo "ok $msg"
  fi
}

run() {
  users=$1
  shift
  printf '%s\n' "$users" > "$tmp/user.count"
  : > "$tmp/php.args"
  rm -f "$tmp/supervisord.ran"
  printf 'listen 80;\n' > "$tmp/nginx/panel.conf"
  env PATH="$tmp/bin:/usr/bin:/bin" PORT=8080 "$@" /bin/sh "$tmp/start.sh"
}

run 0 ADMIN_EMAIL=admin@example.com ADMIN_PASSWORD=secret-pass
assert "creates first admin when users=0" grep -q 'p:user:make' "$tmp/php.args"
assert "passes admin email" grep -q -- '--email=admin@example.com' "$tmp/php.args"
assert "passes admin password" grep -q -- '--password=secret-pass' "$tmp/php.args"
assert "rewrites nginx port" grep -q 'listen 8080;' "$tmp/nginx/panel.conf"
assert "starts supervisord" test -f "$tmp/supervisord.ran"

run 3 ADMIN_EMAIL=admin@example.com ADMIN_PASSWORD=secret-pass
assert "skips admin when users exist" sh -c '! grep -q p:user:make "$1"' _ "$tmp/php.args"

run '' ADMIN_EMAIL=admin@example.com ADMIN_PASSWORD=secret-pass
assert "skips admin when the user count is unknown" sh -c '! grep -q p:user:make "$1"' _ "$tmp/php.args"
assert "still starts supervisord when the count is unknown" test -f "$tmp/supervisord.ran"

run 0
assert "skips admin when credentials missing" sh -c '! grep -q p:user:make "$1"' _ "$tmp/php.args"

assert "pins Panel v1.15.3 by digest" grep -Eq '^FROM ghcr.io/pterodactyl/panel:v1.15.3@sha256:[0-9a-f]{64}$' "$root/Dockerfile"
assert "does not use :latest" sh -c '! grep -q "^FROM.*:latest" "$1"' _ "$root/Dockerfile"
assert "bakes RECAPTCHA_ENABLED=false" grep -q 'RECAPTCHA_ENABLED=false' "$root/Dockerfile"
assert "bakes DB_DATABASE=panel" grep -q 'DB_DATABASE=panel' "$root/Dockerfile"

if [ "$fail" -ne 0 ]; then
  echo "tests failed" >&2
  exit 1
fi
echo "all tests passed"
