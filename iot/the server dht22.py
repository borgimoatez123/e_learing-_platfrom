import network
import urequests
import ujson
from machine import Pin
import dht
import time
import gc

# === Configuration ===
class Config:
    # WiFi Settings
    WIFI_SSID = "Xiaomi 14T PRO"
    WIFI_PASSWORD = "1234567880"
    
    # Server Settings
    SERVER_URL = "http://10.153.209.96:5000/api/sensors/data"
    HTTP_TIMEOUT = 10  # seconds
    
    # Sensor Thresholds
    TEMP_THRESHOLD = 30.8  # Celsius
    HUMIDITY_THRESHOLD = 47.1  # Percentage
    
    # Timing Settings
    SENSOR_READ_INTERVAL = 5  # seconds between readings
    SENSOR_READ_DELAY = 2     # seconds before sensor reading
    MAX_SENSOR_RETRIES = 3    # number of retry attempts
    WIFI_CONNECT_TIMEOUT = 20 # seconds to wait for WiFi
    
    # Pin Configuration
    DHT_PIN = 14
    RELAY_PIN = 2
    STATUS_LED_PIN = 2  # Built-in LED (many boards use pin 2)

# === Hardware Setup ===
class Hardware:
    def __init__(self):
        self.dht_pin = Pin(Config.DHT_PIN, Pin.IN)
        self.relay = Pin(Config.RELAY_PIN, Pin.OUT)
        self.status_led = Pin(Config.STATUS_LED_PIN, Pin.OUT)
        self.sensor = dht.DHT22(self.dht_pin)
        
        # Initialize hardware state
        self.relay.value(0)  # Relay OFF initially
        self.status_led.value(0)  # LED OFF initially

# === WiFi Manager ===
class WiFiManager:
    def __init__(self):
        self.wifi = network.WLAN(network.STA_IF)
        
    def connect(self):
        """Connect to WiFi with improved error handling"""
        self.wifi.active(True)
        
        if self.wifi.isconnected():
            print(f"✓ Already connected: {self.wifi.ifconfig()[0]}")
            return True
            
        print(f"🔗 Connecting to WiFi: {Config.WIFI_SSID}")
        self.wifi.connect(Config.WIFI_SSID, Config.WIFI_PASSWORD)
        
        max_wait = Config.WIFI_CONNECT_TIMEOUT
        while max_wait > 0:
            if self.wifi.isconnected():
                break
            max_wait -= 1
            print(f"⏳ Waiting for connection... ({max_wait}s remaining)")
            time.sleep(1)
            
        if self.wifi.isconnected():
            config = self.wifi.ifconfig()
            print(f"✓ Connected! IP: {config[0]}, Gateway: {config[2]}")
            return True
        else:
            print("✗ Failed to connect to WiFi")
            return False
            
    def is_connected(self):
        """Check if WiFi is still connected"""
        return self.wifi.isconnected()
        
    def get_signal_strength(self):
        """Get WiFi signal strength (RSSI)"""
        try:
            return self.wifi.status('rssi') if self.wifi.isconnected() else None
        except:
            return None

# === Sensor Manager ===
class SensorManager:
    def __init__(self, hardware):
        self.hardware = hardware
        
    def read_sensor(self):
        """Read DHT22 sensor with retry mechanism"""
        for attempt in range(Config.MAX_SENSOR_RETRIES):
            try:
                time.sleep(Config.SENSOR_READ_DELAY)
                self.hardware.sensor.measure()
                temp = self.hardware.sensor.temperature()
                hum = self.hardware.sensor.humidity()
                
                # Validate readings
                if self._validate_readings(temp, hum):
                    return temp, hum
                else:
                    print(f"⚠ Invalid sensor readings: T={temp}, H={hum}")
                    
            except OSError as e:
                print(f"⚠ Sensor read failed (attempt {attempt + 1}/{Config.MAX_SENSOR_RETRIES}): {e}")
                time.sleep(1)
                
        return None, None
    
    def _validate_readings(self, temp, hum):
        """Validate sensor readings are within reasonable ranges"""
        if temp is None or hum is None:
            return False
        if temp < -40 or temp > 80:  # DHT22 range: -40 to 80°C
            return False
        if hum < 0 or hum > 100:     # Humidity: 0 to 100%
            return False
        return True

# === Relay Controller ===
class RelayController:
    def __init__(self, hardware):
        self.hardware = hardware
        self.current_state = False
        
    def update_relay(self, temp, hum):
        """Update relay based on temperature and humidity thresholds"""
        should_activate = (temp >= Config.TEMP_THRESHOLD and 
                          hum >= Config.HUMIDITY_THRESHOLD)
        
        if should_activate != self.current_state:
            self.hardware.relay.value(1 if should_activate else 0)
            self.current_state = should_activate
            
            state_text = "ON" if should_activate else "OFF"
            action_text = "Started" if should_activate else "Stopped"
            print(f"🔌 Relay {state_text} -> Air Condition {action_text}")
            
        return "ON" if self.current_state else "OFF"

# === Data Sender ===
class DataSender:
    @staticmethod
    def send_data(temp, hum, relay_state, signal_strength=None):
        """Send sensor data to server"""
        data = {
            "temperature": round(temp, 1),
            "humidity": round(hum, 1),
            "relay": relay_state,
            "timestamp": time.time(),
            "signal_strength": signal_strength
        }
        
        headers = {"Content-Type": "application/json"}
        
        try:
            print(f"📤 Sending data: T={temp:.1f}°C, H={hum:.1f}%, Relay={relay_state}")
            
            response = urequests.post(
                Config.SERVER_URL, 
                data=ujson.dumps(data), 
                headers=headers,
                timeout=Config.HTTP_TIMEOUT
            )
            
            if response.status_code == 200:
                print(f"✓ Server response: {response.status_code}")
            else:
                print(f"⚠ Server error: {response.status_code}")
                
            try:
                response_text = response.text
                if response_text:
                    print(f"📥 Server response: {response_text}")
            except:
                pass  # Ignore response text errors
                
            response.close()
            return True
            
        except Exception as e:
            print(f"✗ Failed to send data to server: {e}")
            return False

# === Status Manager ===
class StatusManager:
    def __init__(self, hardware):
        self.hardware = hardware
        
    def update_status_led(self, wifi_connected):
        """Update status LED based on system status"""
        self.hardware.status_led.value(1 if wifi_connected else 0)
        
    def print_status(self, temp, hum, relay_state, wifi_connected, signal_strength):
        """Print comprehensive status information"""
        print(f"\n📊 === Status Report ===")
        print(f"🌡️  Temperature: {temp:.1f}°C")
        print(f"💧 Humidity: {hum:.1f}%")
        print(f"🔌 Relay: {relay_state}")
        print(f"📡 WiFi: {'Connected' if wifi_connected else 'Disconnected'}")
        if signal_strength:
            print(f"📶 Signal: {signal_strength} dBm")
        print(f"🎯 Thresholds: T≥{Config.TEMP_THRESHOLD}°C, H≥{Config.HUMIDITY_THRESHOLD}%")
        print(f"💾 Free Memory: {gc.mem_free()} bytes")
        print("=" * 25)

# === Main Application ===
class IoTMonitoringSystem:
    def __init__(self):
        print("🚀 Starting IoT Environmental Monitoring System")
        
        # Initialize components
        self.hardware = Hardware()
        self.wifi_manager = WiFiManager()
        self.sensor_manager = SensorManager(self.hardware)
        self.relay_controller = RelayController(self.hardware)
        self.status_manager = StatusManager(self.hardware)
        
        print("✓ Hardware initialized")
        
    def run(self):
        """Main application loop"""
        # Initial WiFi connection
        wifi_connected = self.wifi_manager.connect()
        
        while True:
            try:
                # Check WiFi connection
                if not self.wifi_manager.is_connected():
                    print("📡 WiFi disconnected, reconnecting...")
                    wifi_connected = self.wifi_manager.connect()
                    if not wifi_connected:
                        print("✗ Failed to reconnect, skipping this cycle")
                        time.sleep(10)
                        continue
                else:
                    wifi_connected = True
                
                # Update status LED
                self.status_manager.update_status_led(wifi_connected)
                
                # Read sensor data
                temp, hum = self.sensor_manager.read_sensor()
                if temp is None or hum is None:
                    print("⚠ Could not read from DHT22 after retries")
                    time.sleep(5)
                    continue
                
                # Control relay
                relay_state = self.relay_controller.update_relay(temp, hum)
                
                # Get WiFi signal strength
                signal_strength = self.wifi_manager.get_signal_strength()
                
                # Print status
                self.status_manager.print_status(
                    temp, hum, relay_state, wifi_connected, signal_strength
                )
                
                # Send data to server
                if wifi_connected:
                    self.data_sender.send_data(temp, hum, relay_state, signal_strength)
                
                # Memory cleanup
                gc.collect()
                
            except KeyboardInterrupt:
                print("\n🛑 System shutdown requested")
                break
            except Exception as e:
                print(f"💥 Unexpected error: {e}")
            
            # Wait for next cycle
            time.sleep(Config.SENSOR_READ_INTERVAL)
        
        # Cleanup on exit
        print("🧹 Cleaning up...")
        self.hardware.relay.value(0)  # Turn off relay
        self.hardware.status_led.value(0)  # Turn off LED
        print("👋 System stopped")

# === Initialize Data Sender ===
# (Create as static instance to be used by the main system)
IoTMonitoringSystem.data_sender = DataSender()

# === Main Execution ===
if __name__ == "__main__":
    try:
        system = IoTMonitoringSystem()
        system.run()
    except Exception as e:
        print(f"💥 Critical error: {e}")
        # Emergency cleanup
        try:
            relay = Pin(Config.RELAY_PIN, Pin.OUT)
            relay.value(0)  # Ensure relay is OFF
        except:
            pass