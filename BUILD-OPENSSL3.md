# Building ecryptfs-utils with OpenSSL 3.0

This document explains how to build and install ecryptfs-utils on systems with OpenSSL 3.0 or later.

## Prerequisites

Before building, ensure you have the following dependencies installed:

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

## OpenSSL 3.0 Compatibility

This version of ecryptfs-utils has been patched to work with OpenSSL 3.0. The following changes were made to `src/key_mod/ecryptfs_key_mod_openssl.c`:

1. **RSA structure access**: Replaced direct member access (`key->n`, `key->e`) with `RSA_get0_key()` accessor function
2. **Deprecated functions removed**:
   - `CRYPTO_malloc_init()` - no longer needed
   - `ENGINE_load_builtin_engines()` - deprecated in OpenSSL 3.0
   - `ERR_remove_state(0)` - deprecated, removed
3. **Key generation updated**: Replaced `RSA_generate_key()` with `RSA_generate_key_ex()` using proper BIGNUM initialization

## Build Instructions

### Quick Build (Recommended)

Use the provided build script that handles dependency checking and configuration:

```bash
./build.sh
```

The script will:
- Check for required dependencies
- Detect your OpenSSL version
- Configure with optimal settings
- Build using all available CPU cores

**Options**:
- `PREFIX=/custom/path ./build.sh` - Use custom installation prefix
- `DISABLE_SWIG=1 ./build.sh` - Disable Python bindings

### Manual Build

If you prefer to build manually:

#### 1. Configure the build

```bash
./configure PYTHON=/usr/bin/python2 --prefix=/usr
```

**Note**: Python 2 is required for the SWIG bindings. If you don't need Python bindings, you can disable them with `--disable-swig`.

#### 2. Compile

```bash
make -j$(nproc)
```

This will compile the project using all available CPU cores.

### 3. Install

```bash
sudo make install
```

This installs ecryptfs-utils to the system.

**IMPORTANT**: You must use `--prefix=/usr` when configuring (as shown in step 1) because:
- Mount helpers must be in `/sbin` (not `/usr/local/sbin`)
- The system's `mount` command looks for `mount.ecryptfs` in `/sbin`
- PAM modules need to be in `/lib/security` (not `/usr/local/lib/security`)

### What Gets Installed

With `--prefix=/usr`, the following will be installed:

**Executables**:
- `/usr/bin/` - User utilities (ecryptfs-manager, ecryptfs-stat, etc.)
- `/sbin/` - Mount helpers (mount.ecryptfs, umount.ecryptfs, etc.)
- `/usr/sbin/` - System daemon (ecryptfsd)

**Libraries**:
- `/usr/lib/libecryptfs.so*` - Main library
- `/usr/lib/ecryptfs/` - Key modules (OpenSSL, passphrase)
- `/lib/security/pam_ecryptfs.so` - PAM module

**Documentation**:
- `/usr/share/man/` - Manual pages
- `/usr/share/doc/ecryptfs-utils/` - Documentation

**Development files**:
- `/usr/include/` - Header files
- `/usr/lib/pkgconfig/` - pkg-config file

**Important**: `mount.ecryptfs_private` is installed with the setuid bit set (mode 4755), allowing non-root users to mount/unmount their private encrypted directories. This is required for the private directory functionality to work for regular users.

## Verification

After installation, verify that the utilities are available:

```bash
ecryptfs-manager --version
mount.ecryptfs --help
```

Verify that `mount.ecryptfs_private` has the setuid bit set:

```bash
ls -l /sbin/mount.ecryptfs_private
# Should show: -rwsr-xr-x (note the 's' in permissions)
```

The 's' in the permissions indicates the setuid bit is set, which is required for non-root users to mount their private directories.

## Troubleshooting

### "must be superuser to unmount" error

If you get this error when running `ecryptfs-umount-private`:

```
umount: /home/user/Private: must be superuser to unmount.
```

This means the setuid bit is not set on `mount.ecryptfs_private`. Verify with:

```bash
ls -l /sbin/mount.ecryptfs_private
```

If it shows `-rwxr-xr-x` (without 's'), manually set the setuid bit:

```bash
sudo chmod u+s /sbin/mount.ecryptfs_private
```

After the fix, it should show `-rwsr-xr-x`.

**Note**: The updated `Makefile.am` now sets this automatically during installation, but older builds or installations from distribution packages may not have this set.

### Python.h not found

If you encounter errors about missing `Python.h`, install the Python 2 development headers:

```bash
sudo apt-get install python2-dev
```

### OpenSSL errors during compilation

Ensure you have OpenSSL development headers installed:

```bash
sudo apt-get install libssl-dev
```

You can verify your OpenSSL version with:

```bash
openssl version
```

This build has been tested with OpenSSL 3.0.13.

## Configuration Options

Common configure options:

- `--prefix=/usr` - Install to /usr instead of /usr/local
- `--disable-swig` - Disable Python bindings (avoids Python 2 dependency)
- `--enable-nss` - Enable NSS support (default: auto-detect)

For a full list of options:

```bash
./configure --help
```

## Notes

- The OpenSSL 3.0 port generates deprecation warnings but compiles and links successfully
- These warnings are informational and do not affect functionality
- Future versions may migrate to the new OpenSSL 3.0 EVP API to eliminate warnings
