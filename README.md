# ♿ OKU Smart Parking Validation System (QR Code + IoT)

A full-stack mobile, web, and IoT parking validation system designed to prevent the misuse of reserved Persons with Disabilities (OKU) parking bays in Malaysia. Built as a Final Year Project (PSM) for the Bachelor of Computer Science (Software Engineering) with Honours at **Universiti Malaysia Pahang Al-Sultan Abdullah (UMPSA)**.

---

## 📌 Problem & Solution

Non-OKU drivers frequently occupy reserved OKU parking spaces in public areas and shopping malls due to slow manual enforcement and easily forged car stickers.

This system replaces manual checks with **cloud-verified QR code authentication** connected to a **real-time IoT barrier gate**:
1. OKU drivers register once with their OKU ID and upload their JKM OKU card for administrator verification.
2. Upon arriving at an OKU bay, verified users scan the slot's unique QR code via the app to start a parking session.
3. The app sends an instant command through **Firebase Realtime Database** to an **ESP32** controller, which rotates the servo gate open and switches the slot indicator LED from green to red.
4. Security personnel and administrators monitor live occupancy, handle guest overrides, and export audit logs from dedicated dashboards.

---

## ✨ Key Features

### 👤 OKU User App
- **Account Registration & Verification:** Register using OKU ID and upload an OKU card photo (hosted via Cloudinary) for admin approval.
- **Vehicle Management:** Add, view, and remove registered vehicle plate numbers.
- **QR Code Check-In & Checkout:** Scan the parking bay QR code to open the barrier gate and tap **Check Out** when leaving to close it.
- **Parking History:** View active and past parking sessions with timestamps and slot details.

### 🛡️ Security Personnel Dashboard
- **Real-Time Slot Monitoring:** Color-coded grid displaying all OKU slots (🟢 Vacant / 🔴 Occupied) with vehicle plate number, OKU ID, and session start time.
- **Manual Gate Override:** Open the gate for unregistered OKU guests by logging their vehicle plate number.
- **Force Checkout:** End active sessions manually if a driver forgets to check out.

### 🛠️ Administrator Web Dashboard
- **Pending User Approvals:** Inspect uploaded OKU card images and approve or reject new registrations.
- **Analytics & Access Logs:** View slot usage frequency via bar charts and search historical access logs.
- **CSV Export:** Export parking session logs to CSV for reporting and auditing.

### 🔌 IoT Gate Controller (ESP32)
- **Low-Latency Cloud Sync:** Listens continuously to Firebase Realtime Database (`commands` node) and responds within 1–2 seconds.
- **Automated Barrier & LEDs:** Controls an SG90 servo motor (0° closed / 90° open) and Red/Green status LEDs.
- **Physical Override:** Includes a tactile push button for direct manual gate control.

---

## 🛠️ Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Frontend (Mobile & Web)** | Flutter, Dart |
| **Authentication** | Firebase Authentication |
| **Primary Database** | Cloud Firestore (`users`, `vehicles`, `parking_sessions`, `access_logs`) |
| **IoT Real-Time Sync** | Firebase Realtime Database |
| **Image Storage** | Cloudinary API |
| **IoT Hardware** | ESP32, SG90 Servo Motor, Red/Green LEDs, Push Button, External 5V Supply |
| **Firmware & IDE** | Arduino IDE (`ESP32Servo`, `Firebase Arduino Client Library`), VS Code |

---

## 🔌 Hardware Pinout (ESP32 Prototype)

| Component | ESP32 GPIO Pin | Notes |
| :--- | :--- | :--- |
| **SG90 Servo Motor(s)** | GPIO 13, GPIO 12 | Powered via external 5V supply with shared GND to prevent ESP32 resets |
| **Status LEDs (Red / Green)** | GPIO 32, 33, 25, 26 | Connected via current-limiting resistors |
| **Manual Override Button** | GPIO 27 | Uses ESP32 internal pull-up resistor |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Firebase Project](https://console.firebase.google.com/) (Authentication, Firestore, and Realtime Database enabled)
- [Cloudinary Account](https://cloudinary.com/) (for OKU card image uploads)
- [Arduino IDE](https://www.arduino.cc/en/software) (for flashing the ESP32 firmware)

### 1. Run the Flutter App
```bash
# Clone the repository
git clone [https://github.com/nursabrinazzn/oku-smart-parking-qr.git](https://github.com/nursabrinazzn/oku-smart-parking-qr.git)
cd oku-smart-parking-qr

# Install dependencies
flutter pub get

# Run on Chrome (Web) or connected mobile device
flutter run -d chrome