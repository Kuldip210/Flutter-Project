import urllib.request

img_path = r'C:\Users\karti\.gemini\antigravity\brain\a2ec43ae-ded7-4da7-ac1f-02a1f5a5c085\.user_uploaded\media_1787378774366.jpg'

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

req = urllib.request.Request('http://127.0.0.1:4000/predict', data=body)
req.add_header('Content-Type', f'multipart/form-data; boundary={boundary}')

try:
    res = urllib.request.urlopen(req)
    print("LIVE SERVER RESPONSE:")
    print(res.read().decode('utf-8'))
except Exception as e:
    print("Error:", e)
