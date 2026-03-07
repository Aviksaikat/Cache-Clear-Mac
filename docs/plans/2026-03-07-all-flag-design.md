# Design: Add `--all` Flag for Convenience Cleanup

**Date**: 2026-03-07
**Goal**: Add `--all` flag to enable all cleanup tasks at once (caches + Rust builds + Python venvs)

## Overview

Currently, users who want to clean everything must use: `./clean.sh --rust-builds --python-venvs`

The `--all` flag provides a convenient shorthand for this common use case, while maintaining full backward compatibility.

## Requirements

- Add `--all` flag that enables both `CLEAR_RUST_BUILDS` and `CLEAR_PYTHON_VENVS`
- Update help text to document the new flag
- Update README with usage examples
- Maintain backward compatibility - no default behavior changes
- Non-breaking change - existing scripts using individual flags continue to work

## Implementation Approach

### Code Changes (clean.sh)

**Argument Parsing (lines ~22-50)**
- Add `--all` case handler in the argument parsing while loop
- When detected, set: `CLEAR_RUST_BUILDS=true` and `CLEAR_PYTHON_VENVS=true`
- Update help text to include new flag

**Help Message**
- Add line: `  --all               Clear everything (caches + Rust builds + Python venvs)`
- Keep existing help text but position `--all` as primary convenience option

### README Updates (README.md)

**Usage Section (lines 44-60)**
- Add example: `./clean.sh --all`
- Position it before individual flag examples for discoverability
- Maintain existing individual flag examples for users who want selective cleanup

**Features Section (line 29)**
- Optional: Add mention of `--all` convenience mode in features list

**Important Notes Section (line 95)**
- Optional: Brief note about `--all` being available for comprehensive cleanup

## Changes Summary

| File | Changes | Lines |
|------|---------|-------|
| clean.sh | Add --all flag handler + help text | 3 added |
| README.md | Add --all usage examples + optional notes | ~5 updated |

## Testing Plan

1. Test `./clean.sh --all` executes both Rust and Python cleanup
2. Test `./clean.sh --rust-builds` still works independently
3. Test `./clean.sh --python-venvs` still works independently
4. Test `./clean.sh` without flags still does default cleanup only
5. Verify help message includes `--all` option

## Backward Compatibility

✅ **Fully backward compatible** - no defaults changed, only adds new option
✅ **Non-breaking** - existing usage patterns continue to work
✅ **Convenient** - provides shorthand for common use case
