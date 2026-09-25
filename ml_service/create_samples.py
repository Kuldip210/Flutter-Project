import os
from PIL import Image, ImageDraw

os.makedirs('sample_images', exist_ok=True)

# 1. Cabbage Black Rot (Green with dark patches)
img1 = Image.new('RGB', (200, 200), color=(60, 140, 60))
d1 = ImageDraw.Draw(img1)
d1.rectangle([30, 30, 100, 100], fill=(30, 30, 30))
img1.save('sample_images/cabbage.jpg')

# 2. Corn Rust (Reddish-brown)
img2 = Image.new('RGB', (200, 200), color=(160, 70, 30))
d2 = ImageDraw.Draw(img2)
d2.ellipse([40, 40, 80, 80], fill=(120, 40, 20))
img2.save('sample_images/corn_rust.jpg')

# 3. Yellow Leaf Curl (Yellowish chlorotic)
img3 = Image.new('RGB', (200, 200), color=(210, 200, 50))
img3.save('sample_images/tomato_yellow_leaf_curl.jpg')

# 4. Healthy Leaf (Vibrant green)
img4 = Image.new('RGB', (200, 200), color=(40, 180, 50))
img4.save('sample_images/healthy_leaf.jpg')

print("Sample images successfully created in sample_images/ directory.")
