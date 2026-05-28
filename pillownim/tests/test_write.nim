import std/os
import std/strutils

# Import your library
import pillownim/pillownim


proc testWritePNG() =
  # Create a simple 64x64 RGB image
  let w = 64
  let h = 64
  let c = 3

  var img = Image(
    width: w,
    height: h,
    channels: c,
    data: newSeq[byte](w * h * c)
  )

  # Fill image with a gradient (deterministic, easy to inspect)
  for y in 0..<h:
    for x in 0..<w:
      let i = (y * w + x) * c
      img.data[i + 0] = byte(x * 4)      # R
      img.data[i + 1] = byte(y * 4)      # G
      img.data[i + 2] = 0                # B

  let outPath = currentSourcePath().parentDir / "out_test.png"

  # Remove old file if present
  if fileExists(outPath):
    removeFile(outPath)

  img.savePNG(outPath)

  # Assertions
  doAssert fileExists(outPath), "PNG file was not created"
  doAssert getFileSize(outPath) > 0, "PNG file is empty"

  echo "PNG write test passed → ", outPath


when isMainModule:
  testWritePNG()

