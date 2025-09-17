import network
import urequests
import ujson
from machine import Pin
import time

# === WiFi Config ===
WIFI_SSID = "Xiaomi 14T PRO"
WIFI_PASSWORD = "1234567880"


# === Server Config ===
SERVER_URL = "http://10.153.209.96:5000/api/led"  # Updated to match your server

# === Setup ===
led = Pin(4, Pin.OUT)

# === Improved WiFi Connection ===
def connect_wifi():
    wifi = network.WLAN(network.STA_IF)
    wifi.active(False)
    time.sleep(1)
    wifi.active(True)
    
    if wifi.isconnected():
        wifi.disconnect()
        time.sleep(1)
    
    print("Connecting to WiFi:", WIFI_SSID)
    wifi.connect(WIFI_SSID, WIFI_PASSWORD)
    
    max_wait = 20
    while max_wait > 0:
        if wifi.isconnected():
            break
        max_wait -= 1
        print('Waiting for connection...')
        time.sleep(1)
    
    if wifi.isconnected():
        print('Connected! IP:', wifi.ifconfig()[0])
        return wifi
    else:
        print('Failed to connect to WiFi')
        return None

# === Function to notify server ===
def notify_server(state):
    try:
        data = ujson.dumps({"led": state})
        headers = {"Content-Type": "application/json"}
        res = urequests.post(SERVER_URL, data=data, headers=headers)
        print(f"Notified server: LED {state}, Status: {res.status_code}")
        res.close()
        return True
    except Exception as e:
        print("Error sending to server:", e)
        return False

# Connect to WiFi
wifi = connect_wifi()
if not wifi:
    print("Cannot proceed without WiFi connection")
    # You might want to reset the device here
    # machine.reset()
else:
    print("Server URL:", SERVER_URL)

# === Main Loop ===
while True:
    try:
        # Check WiFi connection
        if not wifi.isconnected():
            print("WiFi disconnected, reconnecting...")
            wifi = connect_wifi()
            if not wifi:
                print("Failed to reconnect, skipping this cycle")
                time.sleep(10)
                continue
        
        # Ask server for command
        res = urequests.get(SERVER_URL)
        
        if res.status_code == 200:
            command = res.json()
            res.close()
            
            print(f"Server command: {command}")
            
            if "led" in command:
                if command["led"] == "on":
                    led.on()
                    print("LED turned ON")
                    notify_server("on")
                elif command["led"] == "off":
                    led.off()
                    print("LED turned OFF")
                    notify_server("off")
            else:
                print("No LED command in response")
        else:
            print(f"Server error: {res.status_code}")
            res.close()

        time.sleep(2)  # Check server every 2 seconds

    except Exception as e:
        print("Error:", e)
        time.sleep(5)