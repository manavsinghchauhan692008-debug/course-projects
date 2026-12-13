# BLE Indoor Navigation (virtual prototype)

GPS does not work well inside buildings. This project estimates where a device is in a room
from the signal strength (RSSI) of four Bluetooth beacons, and uses a motion sensor (IMU) to make the answer steadier.

The beacons, signals and movement are all simulated. No real Bluetooth data was measured.

![Room map and position error from the Python prototype](result.png)

## Files

| File | What it is |
|---|---|
| `ble_prototype.py` | The main simulation: signals, position estimate, privacy controls and graphs |
| `dashboard.html` | A live version for the browser. Switch off a beacon, add noise or turn tracking off |
| `wokwi_imu_test/` | ESP32 + MPU6050 test in Wokwi that counts steps and finds the heading |

## How it works

1. Signal strength gets weaker with distance, so each RSSI value gives a rough distance to one beacon.
2. The distances to the beacons give one position (trilateration).
3. The motion sensor says how far the device moved since the last reading.
4. Mixing the two (sensor fusion) is steadier than using either one alone.

## Result

Average error (RMSE) over 120 simulated readings in a 6 × 5 m room:

| Method | Error |
|---|---|
| Signal strength only | 1.24 m |
| Motion sensor only | 1.25 m |
| Both together | 0.39 m |

## Privacy controls

Tracking works only with consent, the device ID is anonymous and keeps changing, the location is rounded to 0.5 m, and data older than 60 s is deleted.

## Run it

```
pip install numpy matplotlib
python ble_prototype.py
```

For the dashboard, just open `dashboard.html` in a browser.

## Limits

- Walls, people and furniture change real signals, so a real room will give a bigger error.
- Wokwi does not simulate Bluetooth, so the sketch here tests only the motion sensor.

## Help used

This is my course project. I used an AI tool (Claude) to translate the code comments into English,
check that the files run and write this README.
