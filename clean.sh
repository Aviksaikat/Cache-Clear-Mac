#!/bin/bash

# Cache Clearing Script
# Description: This script clears various package manager caches to free up disk space
# Platforms: Works on macOS and Linux, may work on Windows with WSL/cygwin
# Author: Qwen Code
# Date: $(date)

set -e  # Exit immediately if a command exits with a non-zero status

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Parse command line arguments
CLEAR_RUST_BUILDS=false
CLEAR_PYTHON_VENVS=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --rust-builds)
            CLEAR_RUST_BUILDS=true
            shift
            ;;
        --python-venvs)
            CLEAR_PYTHON_VENVS=true
            shift
            ;;
        --all)
            CLEAR_RUST_BUILDS=true
            CLEAR_PYTHON_VENVS=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --rust-builds       Clear all Rust target/ build directories recursively"
            echo "  --python-venvs      Clear all Python virtual environments (uv, pip, hatch, pdm, poetry)"
            echo "  --all               Clear everything (caches + Rust builds + Python venvs)"
            echo "  --help, -h          Show this help message"
            echo ""
            echo "By default, clears caches for npm, uv, Homebrew, and Poetry."
            echo "Use --rust-builds to also clear Rust build artifacts (opt-in)."
            echo "Use --python-venvs to also clear Python virtual environments (opt-in)."
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${BOLD}${CYAN}=================================================="
echo -e "          CACHE CLEARING SCRIPT"
echo -e "==================================================${NC}"
echo ""
echo -e "${BOLD}This script will clear caches for various package managers:${NC}"
echo -e "${BLUE}- npm${NC} (Node.js package manager)"
echo -e "${BLUE}- uv${NC} (Python package installer)"
echo -e "${BLUE}- Homebrew${NC} (macOS/Linux package manager)"
echo -e "${BLUE}- Poetry${NC} (Python dependency management)"
if [ "$CLEAR_RUST_BUILDS" = true ]; then
    echo -e "${BLUE}- Rust${NC} build artifacts (target/ directories)"
fi
if [ "$CLEAR_PYTHON_VENVS" = true ]; then
    echo -e "${BLUE}- Python${NC} virtual environments (.venv, venv, etc.)"
fi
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
echo -e -n "${BOLD}Do you want to proceed with clearing caches? (y/N): ${NC}"
read -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Operation cancelled by user.${NC}"
    exit 0
fi

print_section "Checking for required commands..."

# Check for npm
if command_exists npm; then
    echo -e "${GREEN}[✓]${NC} npm found at: $(which npm)"
    echo -e "${CYAN}[*]${NC} Clearing npm cache..."
    npm cache clean --force
    echo -e "${GREEN}[✓]${NC} npm cache cleared successfully!"
else
    echo -e "${RED}[✗]${NC} npm not found, skipping npm cache clearing"
fi

# Check for uv
if command_exists uv; then
    echo -e "${GREEN}[✓]${NC} uv found at: $(which uv)"
    echo -e "${CYAN}[*]${NC} Clearing uv cache..."
    uv cache prune
    echo -e "${GREEN}[✓]${NC} uv cache cleared successfully!"
else
    echo -e "${RED}[✗]${NC} uv not found, skipping uv cache clearing"
fi

# Check for Homebrew
if command_exists brew; then
    echo -e "${GREEN}[✓]${NC} Homebrew found at: $(which brew)"
    echo -e "${CYAN}[*]${NC} Clearing Homebrew cache..."
    # More aggressive cleanup
    brew cleanup --prune=all
    echo -e "${GREEN}[✓]${NC} Homebrew cache cleared successfully!"
else
    echo -e "${RED}[✗]${NC} Homebrew not found, skipping Homebrew cache clearing"
fi

# Check for Poetry
if command_exists poetry; then
    echo -e "${GREEN}[✓]${NC} Poetry found at: $(which poetry)"
    echo -e "${CYAN}[*]${NC} Clearing Poetry cache..."
    echo "y" | poetry cache clear PyPI --all
    echo -e "${GREEN}[✓]${NC} Poetry cache cleared successfully!"
else
    echo -e "${RED}[✗]${NC} Poetry not found, skipping Poetry cache clearing"
fi

# Clear Rust build directories if flag is set
if [ "$CLEAR_RUST_BUILDS" = true ]; then
    print_section "Clearing Rust build directories..."

    # Check if cargo exists (required for cargo clean)
    if command_exists cargo; then
        echo -e "${GREEN}[✓]${NC} Cargo found at: $(which cargo)"
    else
        echo -e "${RED}[✗]${NC} Cargo not found. cargo clean requires cargo to be installed."
        echo -e "${RED}[✗]${NC} Skipping Rust build cleanup."
        echo ""
        exit 0
    fi

    echo -e "${CYAN}[*]${NC} Searching for Rust target/ directories..."

    # Find all target directories that contain Rust build artifacts
    # We look for Cargo.toml files and check if a target directory exists nearby
    RUST_DIRS_FOUND=0
    TOTAL_SIZE_FREED=0

    # Start from home directory or current directory based on user preference
    echo -e "${MAGENTA}[?]${NC} Where should we search for Rust projects?"
    echo -e "    ${BOLD}1)${NC} Current directory and subdirectories ($(pwd))"
    echo -e "    ${BOLD}2)${NC} Home directory and subdirectories (~)"
    echo -e -n "${BOLD}Enter choice (1 or 2, default: 1): ${NC}"
    read -n 1 -r SEARCH_CHOICE
    echo

    SEARCH_PATH="$(pwd)"
    if [[ $SEARCH_CHOICE == "2" ]]; then
        SEARCH_PATH="$HOME"
    fi

    echo -e "${CYAN}[*]${NC} Searching in: ${BOLD}$SEARCH_PATH${NC}"
    echo -e "${CYAN}[*]${NC} This may take a while for large directory trees..."
    echo ""

    # Find all Cargo.toml files and check for adjacent target directories
    while IFS= read -r -d '' cargo_file; do
        project_dir=$(dirname "$cargo_file")
        target_dir="$project_dir/target"

        if [ -d "$target_dir" ]; then
            # Calculate size before deletion
            if command_exists du; then
                size_kb=$(du -sk "$target_dir" 2>/dev/null | cut -f1)
                size_mb=$((size_kb / 1024))
                TOTAL_SIZE_FREED=$((TOTAL_SIZE_FREED + size_mb))

                echo -e "${BLUE}[→]${NC} Found: ${BOLD}$target_dir${NC} (${YELLOW}${size_mb}MB${NC})"
            else
                echo -e "${BLUE}[→]${NC} Found: ${BOLD}$target_dir${NC}"
            fi

            # Run cargo clean in the project directory
            if (cd "$project_dir" && cargo clean 2>/dev/null); then
                echo -e "${GREEN}[✓]${NC} Cleared: $project_dir (cargo clean)"
                RUST_DIRS_FOUND=$((RUST_DIRS_FOUND + 1))
            else
                echo -e "${RED}[✗]${NC} Failed to run cargo clean in $project_dir"
            fi
            echo ""
        fi
    done < <(find "$SEARCH_PATH" -name "Cargo.toml" -type f -print0 2>/dev/null)

    echo ""
    if [ $RUST_DIRS_FOUND -eq 0 ]; then
        echo -e "${YELLOW}[!]${NC} No Rust build directories found"
    else
        echo -e "${GREEN}[✓]${NC} Cleared ${BOLD}$RUST_DIRS_FOUND${NC} Rust build director(y/ies)"
        if command_exists du; then
            echo -e "${GREEN}[✓]${NC} Approximate space freed: ${BOLD}${GREEN}${TOTAL_SIZE_FREED}MB${NC}"
        fi
    fi
fi

# Clear Python virtual environments if flag is set
if [ "$CLEAR_PYTHON_VENVS" = true ]; then
    print_section "Clearing Python virtual environments..."

    # Check if python exists
    if command_exists python || command_exists python3; then
        echo -e "${GREEN}[✓]${NC} Python found"
    else
        echo -e "${YELLOW}[!]${NC} Python not found, but proceeding to search for virtual environments..."
    fi

    echo -e "${CYAN}[*]${NC} Searching for Python virtual environments..."

    # Common virtual environment directory names
    VENV_NAMES=(".venv" "venv" "env" ".env" "__pypackages__" ".hatch")
    VENVS_FOUND=0
    TOTAL_VENV_SIZE_FREED=0

    # Start from home directory or current directory based on user preference
    echo -e "${MAGENTA}[?]${NC} Where should we search for Python virtual environments?"
    echo -e "    ${BOLD}1)${NC} Current directory and subdirectories ($(pwd))"
    echo -e "    ${BOLD}2)${NC} Home directory and subdirectories (~)"
    echo -e -n "${BOLD}Enter choice (1 or 2, default: 1): ${NC}"
    read -n 1 -r VENV_SEARCH_CHOICE
    echo

    VENV_SEARCH_PATH="$(pwd)"
    if [[ $VENV_SEARCH_CHOICE == "2" ]]; then
        VENV_SEARCH_PATH="$HOME"
    fi

    echo -e "${CYAN}[*]${NC} Searching in: ${BOLD}$VENV_SEARCH_PATH${NC}"
    echo -e "${CYAN}[*]${NC} This may take a while for large directory trees..."
    echo ""

    # Function to check if a directory is a Python virtual environment
    is_python_venv() {
        local dir="$1"
        # Check for common venv indicators
        if [ -f "$dir/pyvenv.cfg" ] || \
           [ -f "$dir/bin/activate" ] || \
           [ -f "$dir/Scripts/activate.bat" ] || \
           [ -f "$dir/bin/python" ] || \
           [ -f "$dir/Scripts/python.exe" ]; then
            return 0
        fi
        return 1
    }

    # Search for each common venv directory name
    for venv_name in "${VENV_NAMES[@]}"; do
        echo -e "${CYAN}[*]${NC} Searching for ${BOLD}$venv_name${NC} directories..."

        while IFS= read -r -d '' venv_dir; do
            # Verify it's actually a Python virtual environment
            if is_python_venv "$venv_dir"; then
                # Calculate size before deletion
                if command_exists du; then
                    size_kb=$(du -sk "$venv_dir" 2>/dev/null | cut -f1)
                    size_mb=$((size_kb / 1024))
                    TOTAL_VENV_SIZE_FREED=$((TOTAL_VENV_SIZE_FREED + size_mb))

                    echo -e "${BLUE}[→]${NC} Found: ${BOLD}$venv_dir${NC} (${YELLOW}${size_mb}MB${NC})"
                else
                    echo -e "${BLUE}[→]${NC} Found: ${BOLD}$venv_dir${NC}"
                fi

                # Remove the virtual environment directory
                rm -rf "$venv_dir"
                echo -e "${GREEN}[✓]${NC} Cleared: $venv_dir"
                VENVS_FOUND=$((VENVS_FOUND + 1))
                echo ""
            fi
        done < <(find "$VENV_SEARCH_PATH" -type d -name "$venv_name" -print0 2>/dev/null)
    done

    # Also check for Poetry virtual environments in cache directory
    if command_exists poetry; then
        POETRY_CACHE_DIR=$(poetry config cache-dir 2>/dev/null)
        if [ -n "$POETRY_CACHE_DIR" ] && [ -d "$POETRY_CACHE_DIR/virtualenvs" ]; then
            echo -e "${CYAN}[*]${NC} Checking Poetry virtualenvs cache..."

            while IFS= read -r -d '' poetry_venv; do
                if [ -d "$poetry_venv" ]; then
                    if command_exists du; then
                        size_kb=$(du -sk "$poetry_venv" 2>/dev/null | cut -f1)
                        size_mb=$((size_kb / 1024))
                        TOTAL_VENV_SIZE_FREED=$((TOTAL_VENV_SIZE_FREED + size_mb))

                        echo -e "${BLUE}[→]${NC} Found Poetry venv: ${BOLD}$poetry_venv${NC} (${YELLOW}${size_mb}MB${NC})"
                    else
                        echo -e "${BLUE}[→]${NC} Found Poetry venv: ${BOLD}$poetry_venv${NC}"
                    fi

                    rm -rf "$poetry_venv"
                    echo -e "${GREEN}[✓]${NC} Cleared: $poetry_venv"
                    VENVS_FOUND=$((VENVS_FOUND + 1))
                    echo ""
                fi
            done < <(find "$POETRY_CACHE_DIR/virtualenvs" -maxdepth 1 -mindepth 1 -type d -print0 2>/dev/null)
        fi
    fi

    echo ""
    if [ $VENVS_FOUND -eq 0 ]; then
        echo -e "${YELLOW}[!]${NC} No Python virtual environments found"
    else
        echo -e "${GREEN}[✓]${NC} Cleared ${BOLD}$VENVS_FOUND${NC} Python virtual environment(s)"
        if command_exists du; then
            echo -e "${GREEN}[✓]${NC} Approximate space freed: ${BOLD}${GREEN}${TOTAL_VENV_SIZE_FREED}MB${NC}"
        fi
    fi
fi

echo ""
echo -e "${BOLD}${GREEN}=================================================="
echo -e "           CACHE CLEARING COMPLETE!"
echo -e "==================================================${NC}"
echo ""
echo -e "${BOLD}Summary:${NC}"
echo -e "${GREEN}✓${NC} npm cache: cleared if npm was installed"
echo -e "${GREEN}✓${NC} uv cache: cleared if uv was installed"
echo -e "${GREEN}✓${NC} Homebrew cache: cleared if Homebrew was installed"
echo -e "${GREEN}✓${NC} Poetry cache: cleared if Poetry was installed"
if [ "$CLEAR_RUST_BUILDS" = true ]; then
    echo -e "${GREEN}✓${NC} Rust build directories: cleared if --rust-builds flag was used"
fi
if [ "$CLEAR_PYTHON_VENVS" = true ]; then
    echo -e "${GREEN}✓${NC} Python virtual environments: cleared if --python-venvs flag was used"
fi
echo ""
echo -e "${CYAN}Note:${NC} This script works on macOS and Linux."
echo -e "      It may work on Windows with WSL or Cygwin."