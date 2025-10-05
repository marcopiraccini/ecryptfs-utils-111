#!/bin/bash
#
# Build script for ecryptfs-utils with OpenSSL 3.0 support
#
# This script configures and builds ecryptfs-utils.
# For installation, run: sudo make install
#

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored messages
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check dependencies
print_info "Checking dependencies..."

missing_deps=()

command -v gcc >/dev/null 2>&1 || missing_deps+=("gcc")
command -v make >/dev/null 2>&1 || missing_deps+=("make")
command -v autoconf >/dev/null 2>&1 || missing_deps+=("autoconf")
command -v python2 >/dev/null 2>&1 || missing_deps+=("python2")

# Check for required headers/libraries
if ! pkg-config --exists libcrypto 2>/dev/null; then
    missing_deps+=("libssl-dev")
fi

if ! pkg-config --exists nss 2>/dev/null; then
    missing_deps+=("libnss3-dev")
fi

if [ ! -f /usr/include/keyutils.h ]; then
    missing_deps+=("libkeyutils-dev")
fi

if [ ! -f /usr/include/security/pam_modules.h ]; then
    missing_deps+=("libpam0g-dev")
fi

if [ ${#missing_deps[@]} -ne 0 ]; then
    print_error "Missing dependencies: ${missing_deps[*]}"
    print_info "Install them with:"
    echo "    sudo apt-get install build-essential autoconf automake libtool \\"
    echo "        libpam0g-dev libkeyutils-dev libnss3-dev libssl-dev \\"
    echo "        python2-dev gettext intltool"
    exit 1
fi

print_info "All dependencies found!"

# Check OpenSSL version
openssl_version=$(openssl version | awk '{print $2}')
print_info "OpenSSL version: $openssl_version"

if [[ $openssl_version == 3.* ]]; then
    print_info "OpenSSL 3.x detected - using patched code"
elif [[ $openssl_version == 1.1.* ]]; then
    print_warn "OpenSSL 1.1.x detected - may have compatibility issues"
else
    print_warn "Unexpected OpenSSL version: $openssl_version"
fi

# Configuration
print_info "Configuring build..."

# Default prefix
PREFIX="${PREFIX:-/usr}"

# Allow user to override with environment variable
if [ "$PREFIX" != "/usr" ]; then
    print_warn "Using custom prefix: $PREFIX"
    print_warn "Note: Mount helpers may not work correctly unless installed to /usr"
else
    print_info "Using recommended prefix: $PREFIX"
fi

# Configure options
CONFIGURE_OPTS="PYTHON=/usr/bin/python2 --prefix=$PREFIX"

# Allow disabling SWIG bindings
if [ "$DISABLE_SWIG" = "1" ]; then
    print_info "Disabling SWIG/Python bindings"
    CONFIGURE_OPTS="$CONFIGURE_OPTS --disable-swig"
fi

print_info "Running: ./configure $CONFIGURE_OPTS"
./configure $CONFIGURE_OPTS

# Build
print_info "Building..."

# Use all available cores
NCORES=$(nproc 2>/dev/null || echo 1)
print_info "Using $NCORES parallel jobs"

make -j"$NCORES"

# Success message
echo ""
print_info "Build completed successfully!"
echo ""
echo "To install, run:"
echo "    ${GREEN}sudo make install${NC}"
echo ""
echo "Installation paths (with --prefix=$PREFIX):"
echo "  - Executables: $PREFIX/bin/, /sbin/"
echo "  - Libraries: $PREFIX/lib/"
echo "  - Man pages: $PREFIX/share/man/"
echo "  - PAM module: /lib/security/"
echo ""
