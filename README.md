# 🧹 Cache Clear - Clean Up Your System! 🚀

A powerful and easy-to-use cache clearing script that helps free up disk space by removing unnecessary cache files from popular package managers. ⚡

![demo](./media/demo.gif)

## ✨ Features

- 🔍 **Intelligent Detection**: Automatically checks for installed package managers
- 🛡️ **Safe Execution**: Requires user confirmation before making changes
- 🌐 **Cross-Platform**: Tested on Linux & macOS, may not work on Windows properly
- 📊 **Detailed Feedback**: Clear status indicators and progress updates
- 🚫 **Error Handling**: Robust error handling for a smooth experience

## 🖥️ Supported Platforms

- ✅ **Linux**: Full support
- ✅ **macOS**: Full support
- ❌ **Windows**: Not supported (may work with WSL/Cygwin)

## 🛠️ Supported Package Managers

This script clears caches for:

- 📦 **npm** - Node.js package manager
- 🐍 **uv** - Fast Python package installer
- 🍺 **Homebrew** - macOS/Linux package manager
- 📚 **Poetry** - Python dependency management
- 🦀 **Rust** - Clears all `target/` build directories (opt-in with `--rust-builds` flag)
- 🐍 **Python Virtual Environments** - Clears all Python venvs from uv, pip, hatch, pdm, poetry (opt-in with `--python-venvs` flag)

## 📋 Prerequisites

- bash-compatible shell
- At least one of the supported package managers installed

## 🚀 Usage

1. **Make the script executable**:
   ```bash
   chmod +x clean.sh
   ```

2. **Run the script**:
   ```bash
   # Clear package manager caches only (default)
   ./clean.sh

   # Clear everything (caches + Rust builds + Python venvs)
   ./clean.sh --all

   # Clear package manager caches AND Rust build directories
   ./clean.sh --rust-builds

   # Clear package manager caches AND Python virtual environments
   ./clean.sh --python-venvs

   # Clear everything (caches + Rust builds + Python venvs)
   ./clean.sh --rust-builds --python-venvs

   # Show help
   ./clean.sh --help
   ```

3. **Confirm execution** when prompted (press `y` then Enter) ✅

### 🦀 Rust Build Directory Cleanup

The `--rust-builds` flag is an **opt-in** feature that:
- Recursively searches for all Rust projects (identified by `Cargo.toml` files)
- Removes all `target/` directories to free up disk space
- Shows the amount of space freed
- Allows you to choose search location (current directory or home directory)

**Note**: This can free up **significant disk space** as Rust build artifacts can be quite large (often hundreds of MBs per project). Builds will need to be regenerated when you next compile your Rust projects.

### 🐍 Python Virtual Environment Cleanup

The `--python-venvs` flag is an **opt-in** feature that:
- Recursively searches for all Python virtual environments from various tools:
  - **uv**: `.venv` directories
  - **pip/venv**: `.venv`, `venv`, `env`, `.env` directories
  - **hatch**: `.hatch` directories
  - **pdm**: `__pypackages__` directories
  - **poetry**: Both local `.venv` and cached virtualenvs in Poetry's cache directory
- Validates each directory to ensure it's actually a Python virtual environment
- Removes all found virtual environments to free up disk space
- Shows the amount of space freed
- Allows you to choose search location (current directory or home directory)

**Note**: This can free up **substantial disk space** as Python virtual environments often contain hundreds of MBs of dependencies per project. Virtual environments can be easily recreated by running your package manager's install command (e.g., `uv sync`, `poetry install`, `pip install -r requirements.txt`).

## ⚠️ Important Notes

- The script will ask for confirmation before clearing any caches 🤝
- Only installed package managers will be processed automatically 🎯
- Use with caution - clearing caches may impact subsequent package installations until items are re-downloaded ⚡
- The `--rust-builds` flag is **opt-in** and will not run unless explicitly specified 🦀
- Clearing Rust `target/` directories is **safe** but requires recompilation on next build ⚙️
- The `--python-venvs` flag is **opt-in** and will not run unless explicitly specified 🐍
- Clearing Python virtual environments is **safe** but requires reinstalling dependencies when you next work on those projects 📦

## 🤝 Contributing

Contributions are welcome! Feel free to submit a Pull Request. 🌟

---

⭐ **Star this repo if it helped you!** ⭐
