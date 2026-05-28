# Package metadata
version       = "0.1.0"
author        = "Your Name"
description   = "A Pillow-like image processing library for Nim"
license       = "MIT"

# Source layout
srcDir        = "src"
backend       = "c"

# Dependencies (Nim packages only)
requires "nim >= 1.6.0"

# Linker flags for system C libraries
# Users must have libpng and libjpeg installed
switch("passL", "-lpng -ljpeg")

# Optional: fetch STB headers if missing (users rarely need this if you commit csources/)
task fetch_stb, "Downloads stb_image.h and stb_image_write.h":
  exec "mkdir -p src/pillownim/csources"
  exec "curl -o src/pillownim/csources/stb_image.h https://raw.githubusercontent.com/nothings/stb/master/stb_image.h"
  exec "curl -o src/pillownim/csources/stb_image_write.h https://raw.githubusercontent.com/nothings/stb/master/stb_image_write.h"
  echo "STB headers downloaded. You can now build the library."

# No `bin` line – this is a library, not an executable.
