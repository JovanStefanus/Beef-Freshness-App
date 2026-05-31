# fix_icon.py
# Jalankan: python fix_icon.py

from PIL import Image

# Buka gambar asli
img = Image.open('assets/beef_icon.png').convert('RGBA')

# Buat canvas baru yang lebih besar dengan padding
# Ukuran 1024x1024, gambar diperkecil ke 60% di tengah
canvas_size = 1024
padding_ratio = 0.60  # gambar mengisi 60% dari canvas

new_size = int(canvas_size * padding_ratio)
img_resized = img.resize((new_size, new_size), Image.LANCZOS)

# Canvas transparan
canvas = Image.new('RGBA', (canvas_size, canvas_size), (0, 0, 0, 0))

# Tempel gambar di tengah
offset = (canvas_size - new_size) // 2
canvas.paste(img_resized, (offset, offset), img_resized)

# Simpan sebagai foreground
canvas.save('assets/beef_icon_foreground.png')
print("✅ Foreground icon berhasil dibuat!")