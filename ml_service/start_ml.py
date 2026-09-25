import threading
import sys
import os

from app import create_disease_app, create_fertilizer_app

def run_disease_service():
    print("[ML Service] Starting Disease Detection API on http://127.0.0.1:4000/predict")
    disease_app = create_disease_app()
    disease_app.run(host="127.0.0.1", port=4000, debug=False, use_reloader=False)

def run_fertilizer_service():
    print("[ML Service] Starting Fertilizer Prediction API on http://127.0.0.1:5000/predict_fertilizer")
    fertilizer_app = create_fertilizer_app()
    fertilizer_app.run(host="127.0.0.1", port=5000, debug=False, use_reloader=False)

if __name__ == "__main__":
    t1 = threading.Thread(target=run_disease_service, daemon=True)
    t2 = threading.Thread(target=run_fertilizer_service, daemon=True)

    t1.start()
    t2.start()

    print("[SUCCESS] ML Services active on ports 4000 and 5000. Press Ctrl+C to stop.")
    t1.join()
    t2.join()
