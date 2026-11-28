# Ubuntu and WSL development setup

Run setup as your regular user. Select the components you need. System installers request sudo as needed.

To install without cloning, run this once the repository is public and `bootstrap.sh` is available on `main`:

```bash
curl -fsSL https://raw.githubusercontent.com/dotmra/setup/main/bootstrap.sh | bash -s -- git gh php:8.3 composer 'node:lts/*' docker bash
```

The bootstrap requires Bash, curl, and tar. It downloads the current `main` branch into a temporary directory, runs the installer with your selected components, and removes the download on exit. Run it as your regular user so sudo and license prompts can use your terminal. Use `bash -s -- --help` after the pipe to show the available components.

From an existing checkout, you can also run:

```bash
bash install.sh git gh php:8.3 composer 'node:lts/*' docker bash
bash installers/php/8.3.sh
bash installers/php/ext/mssql.sh 8.3
bash installers/composer.sh 8.3
```

Quote `'node:lts/*'` if your shell could expand the wildcard. Run `bash install.sh --help` for the component list. Setup stops at a failed component. Retry that component after resolving the reported error.

Use `php` to select every version script named `MAJOR.MINOR.sh` directly inside `installers/php/`, or `php:8.3` to select one existing version script. Adding or removing a version script updates the selection automatically. You can combine these selections without installing a version twice. For example, `bash install.sh php composer` installs all discovered PHP versions followed by Composer. Each PHP version still requires compatible packages and, except for PHP 8.1 and 8.2, SQL Server drivers for your Ubuntu release. Selecting all versions stops at the first failure, just like any other selection.

## PHP and SQL Server

Each PHP version from 8.0 to 8.6 has its own script and extension list. PHP APT sources are supplied by the machine administrator. This repository checks the configured sources before installing PHP and leaves decisions about adding community PHP repositories to the user.

The extension lists for PHP 8.0–8.4 match the original setup installer, including mcrypt on PHP 8.0 only. PHP 8.5 and 8.6 request the same common extensions where the configured APT source provides them. The installer fails its package check if any requested package is unavailable.

PHP 8.1 and 8.2 install without SQL Server support. On a compatible Ubuntu release, you can add it separately with `bash installers/php/ext/mssql.sh VERSION`, for example `bash installers/php/ext/mssql.sh 8.2`. Other PHP installers still require SQL Server support during installation.

The shared MSSQL installer uses the selected version's PHP build tools, installs both `sqlsrv` and `pdo_sqlsrv`, and verifies them with that version's CLI. It installs Microsoft ODBC Driver 18 if needed. Review Microsoft's license prompt when installing it. If using PHP-FPM or Apache, reload the relevant service and verify extensions in that runtime separately.

The initial compatibility checks use the combinations below from the [Microsoft support matrix](https://learn.microsoft.com/en-us/sql/connect/php/microsoft-php-drivers-for-sql-server-support-matrix). These are installer gates, pending end-to-end testing. Matching PHP packages must also be available for the chosen release.

| Ubuntu amd64 | PHP versions accepted by the MSSQL installer |
| --- | --- |
| 20.04 | 8.0–8.2 |
| 22.04 | 8.0–8.6 |
| 24.04 | 8.3–8.6 |

The newest Microsoft driver uses PHP PIE. Its upstream release is verified with GitHub CLI before use. If GitHub CLI asks for authentication to verify an attestation, sign in with `gh auth login` and retry. Older versions use pinned upstream PECL source archives and the selected PHP version's build tooling. See [Microsoft's installation guide](https://learn.microsoft.com/sql/connect/php/installation-tutorial-linux-mac) and [PHP PIE](https://github.com/php/pie).

Composer is installed as Composer 2. The bootstrap uses the active `php` for its installer. To select a specific already-installed runtime for installation, pass the version directly to `installers/composer.sh`. The installed `composer` command uses the PHP CLI selected by your shell.

## Bash and daily use

The Bash installer places managed snippets in `~/.config/setup/bash` and appends one guarded hook to the existing `~/.bashrc`. NVM setup installs that hook automatically. A new interactive Bash shell loads the configuration. Use `php-switch 8.3` to switch registered PHP CLI and development-tool alternatives. Existing Composer directory links and other machine-specific PHP settings should be reviewed before migrating them.

Copy `config/bash/examples/local.sh` to `~/.config/setup/bash/local.sh` to enable the optional aliases and personal `update` command. The command runs APT maintenance followed by a GitKraken upgrade when the Linux package is installed and the downloaded package is newer. Install GitKraken manually using the [vendor's WSL guide](https://help.gitkraken.com/gitkraken-desktop/windows-subsystem-for-linux/). Editors, AI tools, Git identity, and GitHub account sign-in are manual.

On WSL, `open` uses Windows Explorer when interop is available. Docker setup reuses a working Docker integration. If an existing Docker installation needs attention, start its daemon or enable its WSL integration and retry. For native Docker the installer verifies daemon access with sudo. Configure user access separately if desired.

## Verification status

This is the initial implementation. End-to-end installation, repeat runs, PHP versions installed side by side, and fresh Ubuntu and WSL validation are pending.
