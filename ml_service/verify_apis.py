import urllib.request
import json

print("=== STARTING API VERIFICATION TESTS FOR AGRI BACKEND ===")

# Test 1: Disease Detection (/predict)
img_path = r'sample_images\tomato_yellow_leaf_curl.jpg'
boundary = '----WebKitFormBoundary7MA4YWxkTrZu0gW'
header = (
    f'--{boundary}\r\n'
    f'Content-Disposition: form-data; name="image"; filename="tomato_leaf.jpg"\r\n'
    f'Content-Type: image/jpeg\r\n\r\n'
).encode('utf-8')

footer = f'\r\n--{boundary}--\r\n'.encode('utf-8')

with open(img_path, 'rb') as f:
    img_bytes = f.read()

body = header + img_bytes + footer

req1 = urllib.request.Request('http://localhost:6070/predict', data=body)
req1.add_header('Content-Type', f'multipart/form-data; boundary={boundary}')

try:
    res1 = urllib.request.urlopen(req1)
    res1_data = json.loads(res1.read().decode('utf-8'))
    print("\n[PASS] /predict Endpoint Response (HTTP 200):")
    print(json.dumps(res1_data, indent=2))
except Exception as e:
    print(f"\n[FAIL] /predict Endpoint Error: {e}")

# Test 2: Fertilizer Prediction (/predict_fertilizer)
fertilizer_payload = json.dumps({
    "crop": "Tomato",
    "stage": "Vegetative",
    "soil_type": "Loamy",
    "N": 30,
    "P": 20,
    "K": 35,
    "pH": 6.5,
    "organic_carbon": 0.5,
    "temp": 28,
    "rainfall": 110
}).encode('utf-8')

req2 = urllib.request.Request('http://localhost:6070/predict_fertilizer', data=fertilizer_payload)
req2.add_header('Content-Type', 'application/json')

try:
    res2 = urllib.request.urlopen(req2)
    res2_data = json.loads(res2.read().decode('utf-8'))
    print("\n[PASS] /predict_fertilizer Endpoint Response (HTTP 200):")
    print(json.dumps(res2_data, indent=2))
except Exception as e:
    print(f"\n[FAIL] /predict_fertilizer Endpoint Error: {e}")

print("\n=== VERIFICATION COMPLETE ===")
