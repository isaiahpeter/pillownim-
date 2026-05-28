import pillownim/pillownim

when isMainModule:

  let img = Image(
    width: 2,
    height: 2,
    channels: 3,
    data: @[255,0,0, 0,255,0, 0,0,255, 255,255,0]
  )

  # Test pixel access
  echo "Pixel (0,0): ", img.getPixel(0,0)
  echo "Pixel (1,1): ", img.getPixel(1,1)

  img.setPixel(0,1, @[255,255,255])
  echo "Pixel (0,1) after setPixel: ", img.getPixel(0,1)
  let rgba = img.toRGBA()
  echo "RGBA data: ", rgba.data
  let img1 = loadImage("IMG_20251130_144039_3.jpg")
  let small = img1.resize(100, 100)
  let cropped = img1.crop(10, 10, 50, 50)
  let flipped = img1.flipHorizontal()
  let rotated = img1.rotate90()
  let blur = img1.blurSeparable(2)
  blur.saveJPG("blurSeparable.jpg")
  img1.adjustBrightnessFast(80)
  img1.saveJPG("bright.jpg")
  img1.invertFast()
  img1.saveJPG("invert.jpg")
  cropped.paste(small, 5, 5)
  cropped.saveJPG("output.jpg")
  flipped.saveJPG("flipped.jpg")
  rotated.saveJPG("rotated.jpg")
