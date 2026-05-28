# src/pillownim/internal/stb_wrapper.nim
#{.pragma: stb, header: "stb_image.h".}  # We'll handle the header file
{.pragma: stb, header: "../csources/stb_image.h".}

type
  ImageData* = ptr UncheckedArray[uint8]
    ## Pointer to raw image data from stb_image.

proc stbi_load*(filename: cstring; width, height, channels: ptr cint; desired_channels: cint): ImageData
  {.importc: "stbi_load", stb.}
  ## Low-level call to load an image.

proc stbi_image_free*(data: pointer)
  {.importc: "stbi_image_free", stb.}
  ## Free the memory allocated by stb_image.
