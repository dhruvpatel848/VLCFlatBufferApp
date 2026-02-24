#!/bin/bash
# Note: Ensure flatc compiler is installed (e.g., brew install flatbuffers on macOS)
flatc --swift -o ../Sources/Models VideoItem.fbs
