import zlib
import struct
import os

def make_solid_png(width, height, color):
    # color is a tuple of (R, G, B)
    png = b'\x89PNG\r\n\x1a\n'
    ihdr = struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)
    png += struct.pack('>I', 13) + b'IHDR' + ihdr + struct.pack('>I', zlib.crc32(b'IHDR' + ihdr))
    
    row = b'\x00' + bytes(color) * width
    img_data = row * height
    compressed = zlib.compress(img_data)
    
    png += struct.pack('>I', len(compressed)) + b'IDAT' + compressed + struct.pack('>I', zlib.crc32(b'IDAT' + compressed))
    png += struct.pack('>I', 0) + b'IEND' + struct.pack('>I', zlib.crc32(b'IEND'))
    return png

# Create output folder
out_dir = "/Users/classfunc/Documents/Office/bamboo-office/src/themes/bamboo"
os.makedirs(out_dir, exist_ok=True)

# Bamboo Green: #4A7C59 (R:74, G:124, B:89)
bamboo_color = (74, 124, 89)

# Write images
with open(os.path.join(out_dir, "header.png"), "wb") as f:
    f.write(make_solid_png(3000, 200, bamboo_color))
    print("Generated header.png")

with open(os.path.join(out_dir, "footer.png"), "wb") as f:
    f.write(make_solid_png(3000, 100, bamboo_color))
    print("Generated footer.png")

with open(os.path.join(out_dir, "preview.png"), "wb") as f:
    f.write(make_solid_png(680, 100, bamboo_color))
    print("Generated preview.png")
