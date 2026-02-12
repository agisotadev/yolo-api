# Ghostty Library Setup

## Overview

The ghostty package requires `libghostty.a` (a static library) to be present in `ghostty/Vendor/lib/`.
The headers are provided in `ghostty/Vendor/include/`.

## Current Setup

This directory contains a **stub library** (`libghostty.a`) that allows the Swift build to succeed,
but does not provide actual terminal functionality. The terminal views will compile but won't
function as embedded terminals until a real ghostty library is built.

### Version

The headers are from ghostty commit: `9fb03ba55c9e53901193187d5c43341f5b1b430d`

## Building the Real Library

To get full embedded terminal functionality, you need to build ghostty from source using Zig:

### Prerequisites

1. Install Zig (0.13.0 or later recommended):
   ```bash
   # Using Homebrew
   brew install zig
   
   # Or download from https://ziglang.org/download/
   ```

2. Clone ghostty repository:
   ```bash
   git clone https://github.com/ghostty-org/ghostty.git
   cd ghostty
   git checkout 9fb03ba55c9e53901193187d5c43341f5b1b430d
   ```

### Building libghostty.a

```bash
# Build the library with Zig
zig build libghostty -Doptimize=ReleaseFast

# The library will be at:
# zig-out/lib/libghostty.a

# Copy to the Vendor directory
cp zig-out/lib/libghostty.a /Users/marklindgreen/_Q/apps/counter/ghostty/Vendor/lib/
```

### Universal Binary (arm64 + x86_64)

For a universal binary that works on both Apple Silicon and Intel Macs:

```bash
# Build for arm64
zig build libghostty -Doptimize=ReleaseFast -Dtarget=aarch64-macos-none

# Build for x86_64  
zig build libghostty -Doptimize=ReleaseFast -Dtarget=x86_64-macos-none

# Create universal binary
lipo -create \
  zig-out/lib/libghostty.a \
  zig-out/lib/libghostty.a \
  -output /Users/marklindgreen/_Q/apps/counter/ghostty/Vendor/lib/libghostty.a
```

## Stub Library Details

The stub library provides minimal implementations of all ghostty C API functions:

- All init functions return success/default values
- All create functions return dummy pointers
- All query functions return empty/false values
- All action functions are no-ops

This allows the Swift code to link and compile, but the terminal will not render
actual terminal content until a real library is used.

## Files

- `Vendor/include/ghostty.h` - C header with all type definitions and function declarations
- `Vendor/lib/libghostty.a` - The static library (currently a stub)
- `Vendor/VERSION` - Git commit hash of the ghostty version used for headers

## Troubleshooting

### Build fails with "library 'ghostty' not found"

The `libghostty.a` file is missing. Run the build script or create the stub:

```bash
cd /Users/marklindgreen/_Q/apps/counter/ghostty
# The stub library should already be present in Vendor/lib/
ls -la Vendor/lib/
```

### Version mismatch warnings

If you see warnings about macOS version mismatches, the library was built for a
newer macOS version than the deployment target. This is usually harmless but can
be fixed by rebuilding ghostty with the correct target.

### Undefined symbols

If ghostty adds new API functions, the stub library will need to be regenerated
with the new function signatures. Check the ghostty header file for any new
functions and add stub implementations to match.
