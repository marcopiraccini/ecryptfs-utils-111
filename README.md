# eCryptfs with OpenSSL 3.0 Support

This is a fork of **ecryptfs-utils** with patches to support **OpenSSL 3.0+**.

## About This Fork

The original ecryptfs-utils was written for OpenSSL 1.x and fails to compile with OpenSSL 3.0 due to API changes. This fork includes compatibility patches to build successfully with modern OpenSSL versions.

### Original Project

- **Original Source**: ecryptfs-utils version 111
- **Original Authors**: See [COPYING](COPYING) and source file headers
- **Original Website**: http://ecryptfs.org/
- **License**: GPL-2.0 with OpenSSL linking exception (see [COPYING](COPYING))

### What's New in This Fork

- ✅ **OpenSSL 3.0 compatibility** - Updated deprecated API calls
- ✅ **Build script** - Automated dependency checking and configuration
- ✅ **Fixed setuid installation** - `mount.ecryptfs_private` now installs with proper permissions
- ✅ **Python 2 support** - Configured for Python 2.7 bindings
- ✅ **Documentation** - Comprehensive build and installation guide

See [MODIFICATIONS.md](MODIFICATIONS.md) for detailed changes.

## Quick Start

### Prerequisites

```bash
sudo apt-get update
sudo apt-get install -y \
    build-essential \
    autoconf \
    automake \
    libtool \
    libpam0g-dev \
    libkeyutils-dev \
    libnss3-dev \
    libssl-dev \
    python2-dev \
    gettext \
    intltool
```

### Build

```bash
./build.sh
```

### Install

```bash
sudo make install
```

### Verify

```bash
ls -l /sbin/mount.ecryptfs_private
# Should show: -rwsr-xr-x (setuid bit set)
```

## Documentation

- **[BUILD-OPENSSL3.md](BUILD-OPENSSL3.md)** - Detailed build instructions and troubleshooting
- **[MODIFICATIONS.md](MODIFICATIONS.md)** - List of all changes made in this fork
- **[doc/](doc/)** - Original eCryptfs documentation

## What is eCryptfs?

eCryptfs is a POSIX-compliant enterprise cryptographic stacked filesystem for Linux. It provides transparent encryption of files stored on an underlying filesystem, with support for:

- Multiple encryption ciphers (AES, Blowfish, etc.)
- Public key encryption
- Filename encryption
- Per-file encryption keys
- Transparent operation (no special tools needed after mount)

**Important**: Always maintain backups of your encrypted data and store your encryption keys securely. Without your keys/passphrase, data recovery is impossible.

## Requirements

- Linux kernel 2.6.19 or above with:
  - Crypto API support
  - Key retention support
  - eCryptfs filesystem support
- OpenSSL 3.0+ or OpenSSL 1.1.1
- keyutils library
- NSS library
- PAM library

## Lead Developers (Original Project)

- Tyler Hicks (kernel)
- Dustin Kirkland (userspace)

**Contributors**: Michael Halcrow, Michael C. Thompson, Kent Yoder, Trevor Highland, Theresa Nelson

**This Fork Maintained By**: Marco Piraccini <marco.piraccini@gmail.com> (OpenSSL 3.0 compatibility patches)

## License

This software is licensed under the **GNU General Public License version 2** with an **OpenSSL linking exception** for the OpenSSL key module.

See [COPYING](COPYING) for the complete license text.

### OpenSSL Exception

The OpenSSL key module includes a special exception allowing it to link with the OpenSSL library, which has a license that would otherwise be incompatible with GPL-2.0. This exception only applies to linking with OpenSSL; all other terms of GPL-2.0 apply.

## Contributing

Contributions are welcome! This fork focuses on maintaining compatibility with modern OpenSSL versions while preserving the original functionality.

When contributing:
1. Maintain GPL-2.0 license compatibility
2. Preserve existing copyright notices
3. Add your copyright to files you substantially modify
4. Document your changes in MODIFICATIONS.md
5. Test with both OpenSSL 3.0+ and 1.1.1 if possible

## Support and Issues

For issues specific to OpenSSL 3.0 compatibility, please file an issue in this repository.

For general eCryptfs questions, refer to:
- Original website: http://ecryptfs.org/
- Kernel documentation: Documentation/filesystems/ecryptfs.txt

## Disclaimer

**Use at your own risk.** While this fork maintains the cryptographic integrity of the original software, always:
- Test thoroughly before using in production
- Maintain backups of important data
- Store encryption keys securely
- Verify the integrity of your encrypted data regularly

As with any encryption software: **No warranty is provided.** See the GPL-2.0 license for details.
