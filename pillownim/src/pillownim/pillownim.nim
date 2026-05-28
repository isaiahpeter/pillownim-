# src/pillownim/pillownim.nim
import internal/stb_wrapper
{.passC: "-DSTB_IMAGE_IMPLEMENTATION".}
{.passC: "-DSTB_IMAGE_WRITE_IMPLEMENTATION".}
{.passC: "-I.".}

type
  Image* = ref object
    width*, height*: int
    channels*: int
    data*: seq[byte]

# -------------------------------------------------
# Image Loading
# -------------------------------------------------
proc loadImage*(path: string): Image =
  var width, height, channels: cint
  let cPath = path.cstring

  let rawData = stbi_load(cPath, addr width, addr height, addr channels, 0)

  if rawData.isNil:
    raise newException(IOError, "Failed to load image: " & path)

  let dataSize = width.int * height.int * channels.int
  result = Image(
    width: width.int,
    height: height.int,
    channels: channels.int,
    data: newSeq[byte](dataSize)
  )

  copyMem(addr result.data[0], rawData, dataSize)
  stbi_image_free(rawData)

# -------------------------------------------------
# Image Saving
# -------------------------------------------------
proc stbi_write_png*(filename: cstring,
                     w, h, comp: cint,
                     data: pointer,
                     stride_in_bytes: cint): cint
     {.importc, header: "stb_image_write.h".}

proc stbi_write_jpg*(filename: cstring,
                     w, h, comp: cint,
                     data: pointer,
                     quality: cint): cint
     {.importc, header: "stb_image_write.h".}

proc stbi_write_bmp*(filename: cstring,
                     w, h, comp: cint,
                     data: pointer): cint
     {.importc, header: "stb_image_write.h".}

proc stbi_write_tga*(filename: cstring,
                     w, h, comp: cint,
                     data: pointer): cint
     {.importc, header: "stb_image_write.h".}

# Add saveJPG, saveBMP etc. similarly if desired

# -------------------------------------------------
# Friendly Image Save Methods
# -------------------------------------------------
proc savePNG*(img: Image, path: string)=
  discard stbi_write_png(path.cstring, img.width, img.height, img.channels,
                 addr img.data[0], img.width * img.channels)

proc saveJPG*(img: Image, path: string, quality: int = 90) =
  discard stbi_write_jpg(path.cstring, img.width, img.height, img.channels,
                 addr img.data[0], quality)

proc saveBMP*(img: Image, path: string) =
  discard stbi_write_bmp(path.cstring, img.width, img.height, img.channels,
                 addr img.data[0])

proc saveTGA*(img: Image, path: string) =
  discard stbi_write_tga(path.cstring, img.width, img.height, img.channels,
                 addr img.data[0])

# -------------------------------------------------
# Pixel Access Helpers
# -------------------------------------------------

# Nim-friendly byte conversion helper
proc b*(x: int): byte = byte(x)

# Get pixel at (x, y)
proc getPixel*(img: Image, x, y: int): seq[byte] =
  if x < 0 or x >= img.width or y < 0 or y >= img.height:
    raise newException(IndexDefect, "Pixel coordinates out of bounds")
  let idx = (y * img.width + x) * img.channels
  result = img.data[idx ..< idx + img.channels]

# Set pixel at (x, y) from seq[int] or seq[byte]
proc setPixel*(img: Image, x, y: int, color: seq[int]) =
  if x < 0 or x >= img.width or y < 0 or y >= img.height:
    raise newException(IndexDefect, "Pixel coordinates out of bounds")
  if color.len != img.channels:
    raise newException(ValueError, "Color length does not match image channels")
  let idx = (y * img.width + x) * img.channels
  for i in 0..<img.channels:
    img.data[idx + i] = byte(color[i])

# -------------------------------------------------
# Convenience Methods
# -------------------------------------------------

# Convert to grayscale
proc toGrayscale*(img: Image): Image =
  var gray = Image(
    width: img.width,
    height: img.height,
    channels: 1,
    data: newSeq[byte](img.width * img.height)
  )

  for y in 0..<img.height:
    for x in 0..<img.width:
      let px = img.getPixel(x, y)
      let lum = byte(0.299*float(px[0]) + 0.587*float(px[1]) + 0.114*float(px[2]))
      gray.data[y*img.width + x] = lum

  return gray

# Convert to RGBA (4 channels)
proc toRGBA*(img: Image): Image =
  var rgba = Image(
    width: img.width,
    height: img.height,
    channels: 4,
    data: newSeq[byte](img.width * img.height * 4)
  )

  for y in 0..<img.height:
    for x in 0..<img.width:
      let px = img.getPixel(x, y)
      let idx = (y * img.width + x) * 4
      rgba.data[idx + 0] = px[0]
      rgba.data[idx + 1] = px[1]
      rgba.data[idx + 2] = px[2]
      rgba.data[idx + 3] = if px.len == 4: px[3] else: 255

  return rgba

proc resize*(img: Image, newWidth, newHeight: int): Image =
  ## Simple nearest-neighbor resize
  var outImg = Image(
    width: newWidth,
    height: newHeight,
    channels: img.channels,
    data: newSeq[byte](newWidth * newHeight * img.channels)
  )

  for y in 0..<newHeight:
    let srcY = y * img.height div newHeight
    for x in 0..<newWidth:
      let srcX = x * img.width div newWidth
      let srcPixel = img.getPixel(srcX, srcY)
      outImg.setPixel(x, y, @[int(srcPixel[0]), int(srcPixel[1]), int(srcPixel[2])])
  return outImg

proc crop*(img: Image, x, y, w, h: int): Image =
  if x < 0 or y < 0 or x+w > img.width or y+h > img.height:
    raise newException(ValueError, "Crop rectangle out of bounds")
  var outImg = Image(
    width: w,
    height: h,
    channels: img.channels,
    data: newSeq[byte](w * h * img.channels)
  )
  for j in 0..<h:
    for i in 0..<w:
      outImg.setPixel(i, j, @[int(img.getPixel(x+i, y+j)[0]),
                               int(img.getPixel(x+i, y+j)[1]),
                               int(img.getPixel(x+i, y+j)[2])])
  return outImg

proc flipHorizontal*(img: Image): Image =
  var outImg = Image(
    width: img.width,
    height: img.height,
    channels: img.channels,
    data: newSeq[byte](img.width * img.height * img.channels)
  )
  for y in 0..<img.height:
    for x in 0..<img.width:
      outImg.setPixel(img.width - 1 - x, y, @[int(img.getPixel(x, y)[0]),
                                               int(img.getPixel(x, y)[1]),
                                               int(img.getPixel(x, y)[2])])
  return outImg

proc flipVertical*(img: Image): Image =
  var outImg = Image(
    width: img.width,
    height: img.height,
    channels: img.channels,
    data: newSeq[byte](img.width * img.height * img.channels)
  )
  for y in 0..<img.height:
    for x in 0..<img.width:
      outImg.setPixel(x, img.height - 1 - y, @[int(img.getPixel(x, y)[0]),
                                                int(img.getPixel(x, y)[1]),
                                                int(img.getPixel(x, y)[2])])
  return outImg

proc rotate90*(img: Image): Image =
  var outImg = Image(
    width: img.height,
    height: img.width,
    channels: img.channels,
    data: newSeq[byte](img.width * img.height * img.channels)
  )
  for y in 0..<img.height:
    for x in 0..<img.width:
      outImg.setPixel(img.height - 1 - y, x, @[int(img.getPixel(x, y)[0]),
                                               int(img.getPixel(x, y)[1]),
                                               int(img.getPixel(x, y)[2])])
  return outImg

proc paste*(dest: Image, src: Image, xOffset, yOffset: int) =
  for y in 0..<src.height:
    for x in 0..<src.width:
      let px = src.getPixel(x, y)
      if x + xOffset < dest.width and y + yOffset < dest.height:
        dest.setPixel(x + xOffset, y + yOffset, @[int(px[0]), int(px[1]), int(px[2])])

proc invert*(img: Image) =
  for i in 0..<img.data.len:
    img.data[i] = 255 - img.data[i]

proc adjustBrightness*(img: Image, delta: int) =
  for i in 0..<img.data.len:
    let v = img.data[i].int + delta
    img.data[i] =
      if v < 0: 0.byte
      elif v > 255: 255.byte
      else: byte(v)

proc adjustContrast*(img: Image, factor: float) =
  for i in 0..<img.data.len:
    let v = int((float(img.data[i]) - 128.0) * factor + 128.0)
    img.data[i] =
      if v < 0: 0.byte
      elif v > 255: 255.byte
      else: byte(v)

proc toGrayscaleFast*(img: Image): Image =
  doAssert img.channels >= 3

  var lut = Image(
    width: img.width,
    height: img.height,
    channels: 1,
    data: newSeq[byte](img.width * img.height)
  )

  var j = 0
  for i in countup(0, img.data.len - 1, img.channels):
    let r = img.data[i].int
    let g = img.data[i + 1].int
    let b = img.data[i + 2].int
    lut.data[j] = byte((299*r + 587*g + 114*b) div 1000)
    inc j

  lut

proc applyLUT*(img: Image; lut: array[256, byte])=
  for i in 0..<img.data.len:
    img.data[i] = lut[img.data[i]]

proc brightnessLUT*(delta: int): array[256, byte] =
  var lut: array[256, byte]
  for i in 0..255:
    let v = i + delta
    lut[i] =
      if v < 0: 0.byte
      elif v > 255: 255.byte
      else: byte(v)
  lut

proc adjustBrightnessFast*(img: Image, delta: int) =
  let lut = brightnessLUT(delta)
  img.applyLUT(lut)

proc contrastLUT*(factor: float): array[256, byte] =
  var lut: array[256, byte]
  for i in 0..255:
    let v = int((float(i) - 128.0) * factor + 128.0)
    lut[i] =
      if v < 0: 0.byte
      elif v > 255: 255.byte
      else: byte(v)
  lut

proc adjustContrastFast*(img: Image, factor: float) =
  let lut = contrastLUT(factor)
  img.applyLUT(lut)

import math

proc gammaLUT*(gamma: float): array[256, byte] =
  var lut: array[256, byte]
  let inv = 1.0 / gamma
  for i in 0..255:
    let normalized = float(i) / 255.0
    let corrected = pow(normalized, inv) * 255.0
    lut[i] =
      if corrected < 0: 0.byte
      elif corrected > 255: 255.byte
      else: byte(int(corrected))
  lut

proc adjustGammaFast*(img: Image, gamma: float) =
  let lut = gammaLUT(gamma)
  img.applyLUT(lut)

const invertLUTConst*: array[256, byte] = block:
  var lut: array[256, byte]
  for i in 0..255:
    lut[i] = byte(255 - i)
  lut


proc invertFast*(img: Image) =
  applyLUT(img, invertLUTConst)

proc applyLUTRGB*(img: Image, lut: array[256, byte]) =
  doAssert img.channels >= 3

  var data = img.data
  let c = img.channels

  for i in countup(0, data.len - 1, c):
    data[i]     = lut[data[i]]     # R
    data[i + 1] = lut[data[i + 1]] # G
    data[i + 2] = lut[data[i + 2]] # B

proc blurHorizontal(
  src: seq[byte],
  dst: var seq[byte],
  width, height, channels, radius: int
) =
  let kernelSize = radius * 2 + 1

  for y in 0..<height:
    for c in 0..<channels:
      var sum = 0

      # initial window
      for dx in -radius..radius:
        let x = clamp(dx, 0, width - 1)
        let idx = (y * width + x) * channels + c
        sum += int(src[idx])

      for x in 0..<width:
        let outIdx = (y * width + x) * channels + c
        dst[outIdx] = byte(sum div kernelSize)

        let xRemove = clamp(x - radius, 0, width - 1)
        let xAdd    = clamp(x + radius + 1, 0, width - 1)

        let idxRemove = (y * width + xRemove) * channels + c
        let idxAdd    = (y * width + xAdd) * channels + c

        sum += int(src[idxAdd] - src[idxRemove])

proc blurVertical(
  src: seq[byte],
  dst: var seq[byte],
  width, height, channels, radius: int
) =
  let kernelSize = radius * 2 + 1

  for x in 0..<width:
    for c in 0..<channels:
      var sum = 0

      for dy in -radius..radius:
        let y = clamp(dy, 0, height - 1)
        let idx = (y * width + x) * channels + c
        sum += int(src[idx])

      for y in 0..<height:
        let outIdx = (y * width + x) * channels + c
        dst[outIdx] = byte(sum div kernelSize)

        #let yRemove = clamp(y - radius, 0, height - 1)
        # let yAdd    = clamp(y + radius + 1, 0, height - 1)

        let idxRemove = (y * width + x) * channels + c
        let idxAdd    = (y * width + x) * channels + c

        sum += int(src[idxAdd] - src[idxRemove])

proc blurSeparable*(img: Image; radius: int): Image =
  if radius <= 0:
    return img

  let size = img.width * img.height * img.channels

  var temp = newSeq[byte](size)
  var dst  = newSeq[byte](size)

  blurHorizontal(
    img.data, temp,
    img.width, img.height, img.channels, radius
  )

  blurVertical(
    temp, dst,
    img.width, img.height, img.channels, radius
  )

  Image(
    width: img.width,
    height: img.height,
    channels: img.channels,
    data: dst
  )


# -------------------------------------------------
# Simple test (optional)
# -------------------------------------------------
when isMainModule:
  let img = Image(
    width: 2,
    height: 2,
    channels: 3,
    data: @[255,0,0, 0,255,0, 0,0,255, 255,255,0]
  )

  echo "Pixel (0,0): ", img.getPixel(0,0)
  img.setPixel(0,1, @[255,255,255])
  echo "Pixel (0,1) after setPixel: ", img.getPixel(0,1)

  let gray = img.toGrayscale()
  echo "Grayscale data: ", gray.data

  let rgba = img.toRGBA()
  echo "RGBA data: ", rgba.data

