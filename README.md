# Ubuntu and WSL development setup

Run setup as your regular user. Select the components you need. System installers request sudo as needed.

To install without cloning, run this once the repository is public and `bootstrap.sh` is available on `main`:

```bash
curl -fsSL https://raw.githubusercontent.com/dotmra/setup/main/bootstrap.sh | bash -s -- git gh php composer 'node:lts/*' docker bash
```

The bootstrap requires Bash, curl, and tar. It downloads the current `main` branch into a temporary directory, runs the installer with your selected components, and removes the download on exit. Run it as your regular user so sudo and license prompts can use your terminal. Use `bash -s -- --help` after the pipe to show the available components.

From an existing checkout, you can also run:

```bash
bash install.sh git gh php composer 'node:lts/*' docker bash
bash installers/php/8.3.sh
bash installers/php/ext/mssql.sh 8.3
bash installers/composer.sh 8.3
```

Quote `'node:lts/*'` if your shell could expand the wildcard. Run `bash install.sh --help` for the component list. Setup stops at a failed component. Retry that component after resolving the reported error.

Use `php` to select every version script named `MAJOR.MINOR.sh` directly inside `installers/php/`, or `php:8.3` to select one existing version script. Adding or removing a version script updates the selection automatically. You can combine these selections without installing a version twice. For example, `bash install.sh php composer` installs all discovered PHP versions followed by Composer. Each PHP version still requires compatible packages and, for PHP 8.3 and newer, SQL Server drivers for your Ubuntu release. Selecting all versions stops at the first failure, just like any other selection.

## PHP and SQL Server

Each PHP version from 8.0 to 8.6 has its own script and extension list. Setup configures the signed [Surý PHP APT repository](https://packages.sury.org/php/README.txt) for Ubuntu 22.04, 24.04, and 26.04. Other releases use the configured APT sources.

The extension lists for PHP 8.0–8.4 match the original setup installer, including mcrypt on PHP 8.0 only. PHP 8.5 and 8.6 request the same common extensions where the configured APT source provides them. The installer fails its package check if any requested package is unavailable.

PHP 8.0, 8.1, and 8.2 install without SQL Server support. On a compatible Ubuntu release, you can add it separately with `bash installers/php/ext/mssql.sh VERSION`, for example `bash installers/php/ext/mssql.sh 8.2`. PHP 8.3 and newer still require SQL Server support during installation.

The shared MSSQL installer installs both `sqlsrv` and `pdo_sqlsrv` and verifies them with the selected PHP CLI. For PHP 8.3–8.6 it uses Surý's prebuilt packages. For PHP 8.0–8.2 it builds pinned PECL releases on supported Ubuntu versions. Setup installs Microsoft ODBC Driver 18 if needed. Review Microsoft's license prompt when installing it. If using PHP-FPM or Apache, reload the relevant service and verify extensions in that runtime separately.

The 26.04 row reflects packages verified by this setup. The other rows follow the [Microsoft PHP driver support matrix](https://learn.microsoft.com/en-us/sql/connect/php/microsoft-php-drivers-for-sql-server-support-matrix).

| Ubuntu amd64 | PHP versions accepted by the MSSQL installer |
| --- | --- |
| 20.04 | 8.0–8.2 |
| 22.04 | 8.0–8.6 |
| 24.04 | 8.3–8.6 |
| 26.04 | 8.3–8.6 |

Composer is installed as Composer 2. The bootstrap uses the active `php` for its installer. To select a specific already-installed runtime for installation, pass the version directly to `installers/composer.sh`. The installed `composer` command uses the PHP CLI selected by your shell.

## Bash and daily use

The Bash installer places managed snippets in `~/.config/setup/bash` and appends one guarded hook to the existing `~/.bashrc`. NVM setup installs that hook automatically. A new interactive Bash shell loads the configuration. Use `php-switch 8.3` to switch registered PHP CLI and development-tool alternatives. Existing Composer directory links and other machine-specific PHP settings should be reviewed before migrating them.

Copy `config/bash/examples/local.sh` to `~/.config/setup/bash/local.sh` to enable the optional aliases and personal `update` command. The command runs APT maintenance followed by a GitKraken upgrade when the Linux package is installed and the downloaded package is newer. Install GitKraken manually using the [vendor's WSL guide](https://help.gitkraken.com/gitkraken-desktop/windows-subsystem-for-linux/). Editors, AI tools, Git identity, and GitHub account sign-in are manual.

On WSL, `open` uses Windows Explorer when interop is available. Docker setup reuses a working Docker integration. If an existing Docker installation needs attention, start its daemon or enable its WSL integration and retry. For native Docker the installer verifies daemon access with sudo. Configure user access separately if desired.

## Verification status

On Ubuntu 26.04 WSL2 (amd64), APT resolved all seven PHP versions and their extensions together. The downloaded PHP binaries ran, both SQL Server extensions loaded on PHP 8.3–8.6, and Node LTS and Composer 2 ran in temporary directories. A privileged end-to-end run on a fresh distro is pending.
