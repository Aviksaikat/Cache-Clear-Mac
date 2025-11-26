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
   ./clean.sh
   ```

3. **Confirm execution** when prompted (press `y` then Enter) ✅

## ⚠️ Important Notes

- The script will ask for confirmation before clearing any caches 🤝
- Only installed package managers will be processed automatically 🎯
- Use with caution - clearing caches may impact subsequent package installations until items are re-downloaded ⚡

## 🤝 Contributing

Contributions are welcome! Feel free to submit a Pull Request. 🌟

---

⭐ **Star this repo if it helped you!** ⭐
