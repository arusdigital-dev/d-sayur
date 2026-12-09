#!/bin/bash
set -euo pipefail

runtime_config=/tmp/dsayur-odoo.conf
cp /etc/odoo/odoo.conf.template "$runtime_config"
{
    printf '\ndb_password = %s\n' "$(tr -d '\r\n' </run/secrets/postgres_password)"
    printf 'admin_passwd = %s\n' "$(tr -d '\r\n' </run/secrets/odoo_admin_password)"
} >>"$runtime_config"
chmod 600 "$runtime_config"
chown 100:101 "$runtime_config"
export ODOO_RC="$runtime_config"
unset PASSWORD PASSWORD_FILE

if [[ "${1:-}" == "shell" ]]; then
    shift
    exec setpriv --reuid=100 --regid=101 --clear-groups /entrypoint.sh odoo shell --config="$runtime_config" "$@"
fi

exec setpriv --reuid=100 --regid=101 --clear-groups /entrypoint.sh odoo --config="$runtime_config" "$@"
