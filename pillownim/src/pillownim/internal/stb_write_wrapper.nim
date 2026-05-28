# src/pillownim/internal/stb_write_wrapper.nim
{.pragma: stb_write, header: "../csources/stb_image_write.h".}
{.passC: "-DSTB_IMAGE_WRITE_IMPLEMENTATION".}
{.passC: "-I..".}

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

