# Modifications to Original ecryptfs-utils

This document lists all modifications made to the original ecryptfs-utils for OpenSSL 3.0 compatibility and improved usability.

## Modified Files

### 1. `src/key_mod/ecryptfs_key_mod_openssl.c`

**Purpose**: OpenSSL 3.0 API compatibility

**Changes**:

#### Function: `ecryptfs_openssl_generate_signature()` (line 141)
- **Before**: Direct access to RSA structure members (`key->n`, `key->e`)
- **After**: Use `RSA_get0_key()` accessor function to retrieve RSA components
- **Reason**: RSA structure became opaque in OpenSSL 3.0

```c
// Old code:
nbits = BN_num_bits(key->n);
ebits = BN_num_bits(key->e);
BN_bn2bin(key->n, &(data[i]));
BN_bn2bin(key->e, &(data[i]));

// New code:
const BIGNUM *n, *e;
RSA_get0_key(key, &n, &e, NULL);
nbits = BN_num_bits(n);
ebits = BN_num_bits(e);
BN_bn2bin(n, &(data[i]));
BN_bn2bin(e, &(data[i]));
```

#### Function: `ecryptfs_openssl_read_key()` (line 275)
- **Removed**: `CRYPTO_malloc_init()` - Not needed in OpenSSL 3.0
- **Removed**: `ENGINE_load_builtin_engines()` - Deprecated in OpenSSL 3.0
- **Removed**: `ERR_remove_state(0)` - Deprecated in OpenSSL 1.0.0+
- **Reason**: These functions are no longer available or needed in modern OpenSSL

#### Function: `ecryptfs_openssl_generate_key()` (line 349)
- **Before**: `RSA_generate_key(1024, 65537, NULL, NULL)` (deprecated since OpenSSL 0.9.8)
- **After**: `RSA_generate_key_ex(rsa, 1024, bne, NULL)` with proper BIGNUM initialization
- **Reason**: Old function removed in OpenSSL 3.0

```c
// Old code:
if ((rsa = RSA_generate_key(1024, 65537, NULL, NULL)) == NULL) {
    syslog(LOG_ERR, "Error generating new RSA key\n");
    rc = -ENOMEM;
    goto out;
}

// New code:
rsa = RSA_new();
bne = BN_new();
if (BN_set_word(bne, 65537) != 1) {
    syslog(LOG_ERR, "Error setting BIGNUM value\n");
    rc = -ENOMEM;
    goto out_free_bne;
}
if (RSA_generate_key_ex(rsa, 1024, bne, NULL) != 1) {
    syslog(LOG_ERR, "Error generating new RSA key\n");
    rc = -ENOMEM;
    goto out_free_bne;
}
```

**Copyright Addition**:
```c
* Copyright (C) 2006-2007 International Business Machines Corp.
* Copyright (C) 2025 Marco Piraccini <marco.piraccini@gmail.com>
*            OpenSSL 3.0 compatibility fixes
```

### 2. `src/utils/Makefile.am`

**Purpose**: Automatically set setuid bit on mount helper during installation

**Changes**:

#### Install Hook (line 70-73)
- **Added**: `chmod u+s` command to set setuid bit on `mount.ecryptfs_private`
- **Reason**: Non-root users need elevated privileges to mount/unmount their private directories

```makefile
install-exec-hook:	install-rootsbinPROGRAMS
	-rm -f "$(DESTDIR)/$(rootsbindir)/umount.ecryptfs_private"
	$(LN_S) "mount.ecryptfs_private" "$(DESTDIR)/$(rootsbindir)/umount.ecryptfs_private"
	chmod u+s "$(DESTDIR)/$(rootsbindir)/mount.ecryptfs_private" || true
```

## New Files

### 1. `build.sh`

**Purpose**: Automated build script with dependency checking

**Features**:
- Checks for required dependencies before building
- Detects OpenSSL version
- Configures with optimal settings (Python 2, prefix=/usr)
- Supports environment variables: `PREFIX`, `DISABLE_SWIG`
- Colored output for better user experience
- Uses all available CPU cores for parallel compilation

**Usage**:
```bash
./build.sh                    # Standard build
PREFIX=/usr ./build.sh        # Custom prefix
DISABLE_SWIG=1 ./build.sh     # Without Python bindings
```

### 2. `BUILD-OPENSSL3.md`

**Purpose**: Comprehensive build and installation documentation

**Contents**:
- Prerequisites and dependency installation
- Explanation of OpenSSL 3.0 compatibility changes
- Quick build instructions using `build.sh`
- Manual build instructions
- Installation details and directory layout
- Verification steps
- Troubleshooting guide for common issues

### 3. `README.md`

**Purpose**: Modern GitHub-friendly README

**Contents**:
- Fork description and attribution
- Quick start guide
- Link to original project
- License information with OpenSSL exception explanation
- Contributing guidelines
- Disclaimer and warnings

### 4. `MODIFICATIONS.md`

**Purpose**: This file - detailed changelog of all modifications

## Build System Changes

### Configuration

The build now defaults to:
- **Python**: `/usr/bin/python2` (required for SWIG bindings)
- **Prefix**: `/usr` (recommended to ensure mount helpers are in `/sbin`)

### Regenerated Files

After modifying `Makefile.am`, the following were regenerated:
- `configure` (via autoreconf)
- `Makefile.in`
- Various `Makefile` files in subdirectories

## Testing

All changes have been tested with:
- **OpenSSL Version**: 3.0.13
- **Platform**: Ubuntu Linux 24.04+ (kernel 6.16.3)
- **Python Version**: 2.7.18
- **Build System**: GNU Autotools

**Build Status**: ✅ Compiles successfully with warnings (deprecation warnings are expected and informational only)

## Compatibility

### OpenSSL Versions
- ✅ **OpenSSL 3.0.x** - Fully supported (primary target)
- ⚠️ **OpenSSL 1.1.x** - Should work (not extensively tested in this fork)
- ❌ **OpenSSL 1.0.x** - Not supported

### Deprecation Warnings

The code compiles with deprecation warnings because many OpenSSL 3.0 APIs (like `RSA_*` functions) are now deprecated in favor of the new EVP API. These are informational warnings that do not affect functionality:

```
warning: 'RSA_get0_key' is deprecated: Since OpenSSL 3.0
warning: 'RSA_generate_key_ex' is deprecated: Since OpenSSL 3.0
warning: 'PEM_read_bio_RSAPrivateKey' is deprecated: Since OpenSSL 3.0
```

**Future Enhancement**: Migrate to the EVP API to eliminate these warnings, though this would require more substantial changes.

## License Compliance

All modifications are released under the same license as the original code:
- **GPL-2.0** for general code
- **GPL-2.0 with OpenSSL exception** for OpenSSL-related code

Copyright notices have been preserved and extended where substantial modifications were made.

## Author of Modifications

**Marco Piraccini** <marco.piraccini@gmail.com> - 2025
- OpenSSL 3.0 compatibility patches
- Build system improvements
- Documentation updates

## Original Authors

See [README.md](README.md) and individual source file headers for original authorship information.
