from inference_sdk import InferenceHTTPClient
import cv2
import json
import time
import os
import winsound  # for alarm (Windows)

CLIENT = InferenceHTTPClient(
    api_url="https://detect.roboflow.com",
    api_key="kuTLMmfbwsaXc3vGXTHk"
)

cap = cv2.VideoCapture(0)

log_file = "detections.json"

if not os.path.exists(log_file):
    open(log_file, "w").close()

while True:
    ret, frame = cap.read()
    if not ret:
        break

    result = CLIENT.infer(frame, model_id="ambulance-detect/1")

    detected = len(result["predictions"]) > 0

    if detected:
        print("🚨 AMBULANCE DETECTED → TURN SIGNAL GREEN")

        # 🔊 Alarm sound
        winsound.Beep(1000, 500)

        data = {
            "time": time.strftime("%Y-%m-%d %H:%M:%S"),
            "status": "AMBULANCE",
            "signal": "GREEN"
        }

        with open(log_file, "a") as f:
            f.write(json.dumps(data) + "\n")

    else:
        data = {
            "time": time.strftime("%Y-%m-%d %H:%M:%S"),
            "status": "NORMAL",
            "signal": "RED"
        }

        with open(log_file, "a") as f:
            f.write(json.dumps(data) + "\n")

    cv2.imshow("🚑 Smart Traffic System", frame)

    if cv2.waitKey(1) == 27:
        break

cap.release()
cv2.destroyAllWindows()