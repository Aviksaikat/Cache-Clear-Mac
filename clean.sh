#!/bin/bash

# Cache Clearing Script
# Description: This script clears various package manager caches to free up disk space
# Platforms: Works on macOS and Linux, may work on Windows with WSL/cygwin
# Author: Qwen Code
# Date: $(date)

set -e  # Exit immediately if a command exits with a non-zero status

echo "=================================================="
echo "          CACHE CLEARING SCRIPT"
echo "=================================================="
echo ""
echo "This script will clear caches for various package managers:"
echo "- npm (Node.js package manager)"
echo "- uv (Python package installer)"
echo "- Homebrew (macOS/Linux package manager)"
echo "- Poetry (Python dependency management)"
echo ""

# Function to print section headers
print_section() {
    echo "--------------------------------------------------"
    echo "$1"
    echo "--------------------------------------------------"
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if user wants to continue
read -p "Do you want to proceed with clearing caches? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Operation cancelled by user."
    exit 0
fi

print_section "Checking for required commands..."

# Check for npm
if command_exists npm; then
    echo "[✓] npm found at: $(which npm)"
    echo "[*] Clearing npm cache..."
    npm cache clean --force
    echo "[✓] npm cache cleared successfully!"
else
    echo "[✗] npm not found, skipping npm cache clearing"
fi

# Check for uv
if command_exists uv; then
    echo "[✓] uv found at: $(which uv)"
    echo "[*] Clearing uv cache..."
    uv cache prune
    echo "[✓] uv cache cleared successfully!"
else
    echo "[✗] uv not found, skipping uv cache clearing"
fi

# Check for Homebrew
if command_exists brew; then
    echo "[✓] Homebrew found at: $(which brew)"
    echo "[*] Clearing Homebrew cache..."
    # More aggressive cleanup
    brew cleanup --prune=all
    echo "[✓] Homebrew cache cleared successfully!"
else
    echo "[✗] Homebrew not found, skipping Homebrew cache clearing"
fi

# Check for Poetry
if command_exists poetry; then
    echo "[✓] Poetry found at: $(which poetry)"
    echo "[*] Clearing Poetry cache..."
    echo "y" | poetry cache clear PyPI --all
    echo "[✓] Poetry cache cleared successfully!"
else
    echo "[✗] Poetry not found, skipping Poetry cache clearing"
fi

echo ""
echo "=================================================="
echo "           CACHE CLEARING COMPLETE!"
echo "=================================================="
echo ""
echo "Summary:"
echo "- npm cache: cleared if npm was installed"
echo "- uv cache: cleared if uv was installed"
echo "- Homebrew cache: cleared if Homebrew was installed"
echo "- Poetry cache: cleared if Poetry was installed"
echo ""
echo "Note: This script works on macOS and Linux."
echo "      It may work on Windows with WSL or Cygwin."