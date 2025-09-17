import network
import urequests
import ujson
from machine import Pin
import dht
import time

# === WiFi Config ===
WIFI_SSID = "TOPNET_29D8"
WIFI_PASSWORD = "5m8fmak796"

# === Server Config ===
SERVER_URL = "http://192.168.1.14:5000/api/sensors/data"  # Fixed - removed backticks

# === Pins ===
dht_pin = Pin(14, Pin.IN)   # DHT22 data pin
relay = Pin(2, Pin.OUT)     # Relay control pin

# === Sensor ===
sensor = dht.DHT22(dht_pin)

# === Improved WiFi Connection ===
def connect_wifi():
    wifi = network.WLAN(network.STA_IF)
    wifi.active(False)  # Disable first
    time.sleep(1)
    wifi.active(True)   # Re-enable
    
    if wifi.isconnected():
        wifi.disconnect()
        time.sleep(1)
    
    print("Connecting to WiFi:", WIFI_SSID)
    wifi.connect(WIFI_SSID, WIFI_PASSWORD)
    
    # Wait for connection with timeout
    max_wait = 20
    while max_wait > 0:
        if wifi.isconnected():
            break
        max_wait -= 1
        print('Waiting for connection...')
        time.sleep(1)
    
    if wifi.isconnected():
        print('Connected! Network config:', wifi.ifconfig())
        return wifi
    else:
        print('Failed to connect to WiFi')
        return None

# Connect to WiFi
wifi = connect_wifi()
if not wifi:
    print("Cannot proceed without WiFi connection")
    # You might want to reset the device here
    # machine.reset()
else:
    print("Server URL:", SERVER_URL)

# Main loop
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
        
        sensor.measure()
        temp = sensor.temperature()
        hum = sensor.humidity()
        
        print("Temperature: {:.1f}°C".format(temp))
        print("Humidity: {:.1f}%".format(hum))
        
        # Condition: turn ON relay if temp >= 30.8 AND humidity >= 47.1
        if temp >= 30.8 and hum >= 47.1:
            relay.value(1)  # Turn ON relay (air condition ON)
            relay_state = "ON"
            print("Relay ON -> Air Condition Started")
        else:
            relay.value(0)  # Turn OFF relay
            relay_state = "OFF"
            print("Relay OFF -> Air Condition Stopped")

        # === Send Data to Server ===
        data = {
            "temperature": temp,
            "humidity": hum,
            "relay": relay_state
        }
        
        headers = {"Content-Type": "application/json"}
        
        try:
            response = urequests.post(SERVER_URL, data=ujson.dumps(data), headers=headers)
            print("Server response status:", response.status_code)
            print("Server response:", response.text)
            response.close()
            
            if response.status_code == 201:
                print("✓ Data saved successfully to MongoDB")
            else:
                print("⚠ Server returned status:", response.status_code)
                
        except Exception as e:
            print("✗ Failed to send data to server:", e)

    except OSError as e:
        print("Failed to read sensor:", e)
    except Exception as e:
        print("Unexpected error:", e)
    
    time.sleep(5)  # send every 5 seconds