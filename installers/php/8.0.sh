#!/usr/bin/env bash
set -euo pipefail
installer_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$installer_dir/../../lib/ubuntu.sh"
source "$installer_dir/../../lib/php.sh"

(( $# == 0 )) || die 'This installer takes no arguments.'
install_php 8.0 --without-mssql amqp bcmath bz2 curl gd imap intl ldap mbstring mysql pgsql soap xml xsl zip redis mongodb sqlite3 mcrypt
