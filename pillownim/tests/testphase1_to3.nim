import pillownim/pillownim

# -----------------------------
# Phase 1 — Core Image & Pixels
# -----------------------------

proc testPixelAccess() =
  let img = Image(
    width: 2,
    height: 2,
    channels: 3,
    data: @[
      255, 0, 0,     # (0,0)
      0, 255, 0,     # (1,0)
      0, 0, 255,     # (0,1)
      255, 255, 0    # (1,1)
    ]
  )

  assert img.getPixel(0, 0) == @[255.byte, 0, 0]
  assert img.getPixel(1, 1) == @[255.byte, 255, 0]

  img.setPixel(0, 1, @[255, 255, 255])
  assert img.getPixel(0, 1) == @[255.byte, 255, 255]

# --------------------------------
# Phase 2 — Image Transformations
# --------------------------------

proc testGrayscale() =
  let img = Image(
    width: 1,
    height: 1,
    channels: 3,
    data: @[255, 0, 0] # red
  )

  let gray = img.toGrayscale()
  assert gray.channels == 1
  assert gray.data.len == 1
  assert gray.data[0] > 70 and gray.data[0] < 80  # ~76

proc testRGBAConversion() =
  let img = Image(
    width: 1,
    height: 1,
    channels: 3,
    data: @[10, 20, 30]
  )

  let rgba = img.toRGBA()
  assert rgba.channels == 4
  assert rgba.data == @[10.byte, 20, 30, 255]

# -------------------------------
# Phase 3 — Fast Filters & Blur
# -------------------------------

proc testInvertLUT() =
  let img = Image(
    width: 1,
    height: 1,
    channels: 1,
    data: @[10]
  )

  img.invertFast()
  assert img.data[0] == 245

proc testSeparableBlur() =
  let img = Image(
    width: 3,
    height: 3,
    channels: 1,
    data: @[
      0,   0,   0,
      0, 255,  0,
      0,   0,   0
    ]
  )

  let blurred = img.blurSeparable(1)

  # center should reduce
  assert blurred.data[4] < 255

  # neighbors should gain intensity
  assert blurred.data[1] > 0
  assert blurred.data[3] > 0
  assert blurred.data[5] > 0
  assert blurred.data[7] > 0

# -----------------------------
# Test Runner
# -----------------------------

when isMainModule:
  testPixelAccess()
  testGrayscale()
  testRGBAConversion()
  testInvertLUT()
  testSeparableBlur()

  echo "Phase 1–3 tests passed successfully"

