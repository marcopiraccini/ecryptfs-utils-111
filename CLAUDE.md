# Development Notes for Claude Code

This file provides context for Claude Code (claude.ai/code) when working with this codebase.

## Project Overview

This is a fork of **ecryptfs-utils** (version 111) with patches for **OpenSSL 3.0 compatibility**. The original project provides userspace utilities for the eCryptfs encrypted filesystem on Linux.

## Key Modifications

### 1. OpenSSL 3.0 Compatibility

**File**: `src/key_mod/ecryptfs_key_mod_openssl.c`

The main changes address OpenSSL API changes:
- RSA structure became opaque - use `RSA_get0_key()` instead of direct member access
- Deprecated functions removed: `CRYPTO_malloc_init()`, `ENGINE_load_builtin_engines()`, `ERR_remove_state()`
- Key generation updated: `RSA_generate_key()` → `RSA_generate_key_ex()`

### 2. Installation Fix

**File**: `src/utils/Makefile.am`

Added `chmod u+s` to install hook to set setuid bit on `mount.ecryptfs_private` automatically.

## Build System

- **Build tool**: GNU Autotools (autoconf, automake, libtool)
- **Python**: Requires Python 2.7 for SWIG bindings
- **Recommended configure**: `./configure PYTHON=/usr/bin/python2 --prefix=/usr`

### Quick Build

```bash
./build.sh
```

### Manual Build

```bash
./configure PYTHON=/usr/bin/python2 --prefix=/usr
make -j$(nproc)
sudo make install
```

## Code Style

- **Language**: C (C99)
- **Style**: Linux kernel style with some variations
- **Indentation**: Tabs (8 spaces)
- **Line length**: Generally 80 characters
- **Error handling**: Use syslog for errors, return negative errno values

## Important Files

### Source Code
- `src/key_mod/ecryptfs_key_mod_openssl.c` - OpenSSL key module (modified for OpenSSL 3.0)
- `src/key_mod/ecryptfs_key_mod_passphrase.c` - Passphrase key module
- `src/utils/mount.ecryptfs_private.c` - Setuid mount helper
- `src/libecryptfs/` - Core library

### Documentation
- `README.md` - Main project README (fork-specific)
- `BUILD-OPENSSL3.md` - Build instructions
- `MODIFICATIONS.md` - Detailed changelog
- `COPYING` - GPL-2.0 license
- `README` - Original README

### Build System
- `configure.ac` - Autoconf configuration
- `Makefile.am` - Automake templates
- `build.sh` - Automated build script

## Dependencies

### Build Dependencies
- build-essential (gcc, make, etc.)
- autoconf, automake, libtool
- libssl-dev (OpenSSL 3.0+)
- libpam0g-dev
- libkeyutils-dev
- libnss3-dev
- python2-dev
- gettext, intltool

### Runtime Dependencies
- Linux kernel 2.6.19+ with eCryptfs support
- OpenSSL 3.0+ or 1.1.1
- keyutils
- NSS

## Testing

### Basic Functionality Test
```bash
# Check if binaries are built
ls -la src/utils/.libs/

# Verify setuid bit after installation
ls -l /sbin/mount.ecryptfs_private  # Should show -rwsr-xr-x

# Test utilities
ecryptfs-manager --version
mount.ecryptfs --help
```

### Build Test
```bash
make clean
./build.sh
echo $?  # Should be 0
```

## Common Tasks

### After Modifying Source Files
```bash
make -j$(nproc)
sudo make install
```

### After Modifying Makefile.am
```bash
autoreconf -i
./configure PYTHON=/usr/bin/python2 --prefix=/usr
make -j$(nproc)
```

### After Modifying configure.ac
```bash
autoreconf -i
./configure PYTHON=/usr/bin/python2 --prefix=/usr
make -j$(nproc)
```

## Known Issues

### OpenSSL Deprecation Warnings

The build produces deprecation warnings for OpenSSL 3.0 APIs. These are **expected and safe**:

```
warning: 'RSA_get0_key' is deprecated: Since OpenSSL 3.0
warning: 'RSA_generate_key_ex' is deprecated: Since OpenSSL 3.0
```

**Reason**: OpenSSL 3.0 deprecated low-level RSA functions in favor of the EVP API. A future enhancement would be to migrate to EVP, but the current code works correctly.

### Python 2 Requirement

SWIG bindings require Python 2.7. To build without Python bindings:

```bash
DISABLE_SWIG=1 ./build.sh
```

Or manually:
```bash
./configure --disable-swig --prefix=/usr
```

## Security Considerations

### Setuid Binary

`mount.ecryptfs_private` is a **setuid root binary**. When modifying this file:

1. **Minimize privileged code** - Drop privileges as soon as possible
2. **Validate all inputs** - Especially user-controlled paths
3. **Avoid buffer overflows** - Use safe string functions
4. **Check return values** - Especially for security-critical functions
5. **Follow CERT C guidelines** - For secure coding

### Cryptographic Code

When modifying OpenSSL-related code:

1. **Don't roll your own crypto** - Use OpenSSL APIs correctly
2. **Test thoroughly** - Verify encryption/decryption still works
3. **Review memory handling** - Avoid leaking key material
4. **Check error paths** - Ensure keys are cleared on error

## License

- **License**: GPL-2.0
- **Exception**: OpenSSL linking exception (for `ecryptfs_key_mod_openssl.c`)

When adding new files or making substantial modifications:
1. Add GPL-2.0 header
2. Include copyright notice with your name/email
3. For OpenSSL-related files, include the OpenSSL exception

## Debugging

### Enable Debug Symbols
Already enabled by default with `-g` flag.

### Verbose Build
```bash
make V=1
```

### Debug OpenSSL Issues
```bash
# Enable OpenSSL debug output
export OPENSSL_DEBUG=1

# Test key module directly
ecryptfs-manager
```

### Check Installed Files
```bash
# List all installed files
make install DESTDIR=/tmp/ecryptfs-test
find /tmp/ecryptfs-test -type f
```

## Git Workflow

### Before Committing
```bash
# Clean build test
make clean
./build.sh

# Verify no build artifacts in git
git status
```

### Commit Message Format
```
[Component] Brief description

Detailed explanation of changes.

Fixes: #issue-number (if applicable)
```

Examples:
- `[OpenSSL] Fix memory leak in key generation`
- `[Docs] Update build instructions`
- `[Build] Add macOS support`

## Maintainer

**Marco Piraccini** <marco.piraccini@gmail.com>

- Focus: OpenSSL 3.0 compatibility
- Upstream: Original ecryptfs-utils (no longer actively maintained)

## References

- Original Project: http://ecryptfs.org/
- OpenSSL 3.0 Migration Guide: https://www.openssl.org/docs/man3.0/man7/migration_guide.html
- GPL-2.0 License: https://www.gnu.org/licenses/old-licenses/gpl-2.0.html
- eCryptfs Kernel Docs: Documentation/filesystems/ecryptfs.txt (in Linux kernel source)

## Future Enhancements

Potential improvements for this fork:

1. **Migrate to OpenSSL EVP API** - Eliminate deprecation warnings
2. **Add OpenSSL 1.1.1 compatibility testing** - Ensure backward compatibility
3. **Python 3 support** - Update SWIG bindings for Python 3
4. **CI/CD** - GitHub Actions for automated builds and tests
5. **Packaging** - Create .deb and .rpm packages
6. **Documentation** - Expand user documentation and examples

## Tips for Claude Code

- When modifying C code, maintain the existing code style
- Always test build after changes: `make clean && ./build.sh`
- Check for memory leaks in crypto code with valgrind
- Regenerate autotools files after Makefile.am changes
- Update MODIFICATIONS.md when making significant changes
- Preserve all copyright notices
- When in doubt about OpenSSL API, consult OpenSSL 3.0 documentation
