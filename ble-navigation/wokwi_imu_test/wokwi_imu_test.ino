// ESP32 + MPU6050 (IMU) - Wokwi virtual hardware test
// The motion sensor part of the moving device: count steps and find the heading.
// Wokwi does not simulate BLE, so this sketch tests only the IMU and Serial output.
//
// Wiring: MPU6050 VCC->3V3, GND->GND, SDA->GPIO21, SCL->GPIO22
// libraries.txt needs this line:  Adafruit MPU6050

#include <Wire.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>

Adafruit_MPU6050 mpu;

float heading = 0;                 // degrees (by adding up gyro Z over time)
int steps = 0;
unsigned long lastMs = 0, lastStepMs = 0;

void setup() {
  Serial.begin(115200);
  Wire.begin(21, 22);              // SDA = GPIO21, SCL = GPIO22
  while (!mpu.begin()) {
    Serial.println("MPU6050 not found - check the wiring!");
    delay(1000);
  }
  Serial.println("IMU ready");
  lastMs = millis();
}

void loop() {
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);

  unsigned long now = millis();
  float dt = (now - lastMs) / 1000.0;
  lastMs = now;

  heading += g.gyro.z * 57.2958 * dt;            // rad/s -> deg/s -> degrees

  float mag = sqrt(a.acceleration.x * a.acceleration.x +
                   a.acceleration.y * a.acceleration.y +
                   a.acceleration.z * a.acceleration.z);   // about 9.8 m/s2 at rest

  if (mag > 11.5 && now - lastStepMs > 300) {    // simple step detector
    steps++;
    lastStepMs = now;
  }

  Serial.printf("acc=%.2f m/s2  heading=%.1f deg  steps=%d\n", mag, heading, steps);
  delay(100);
}
