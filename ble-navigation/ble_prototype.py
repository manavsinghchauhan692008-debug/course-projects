"""
BLE Indoor Navigation - VIRTUAL PROTOTYPE
Run it in Google Colab or VS Code. It needs only numpy and matplotlib.

UNIT 1   : BLE RSSI model + location-estimation methods
UNIT 2   : Virtual room + ESP32 beacons (deployment)
UNIT 3   : Position estimate + dashboard + data log
CAPSTONE : IMU sensor fusion (Kalman) + privacy controls + beacon-failure test
"""
import csv, hashlib, hmac
import numpy as np
import matplotlib.pyplot as plt

# ======================= SETTINGS (change these to experiment) =======================
# --- Unit 2: room + beacons ---
ROOM_W, ROOM_H = 6.0, 5.0                                   # room size (metre)
BEACONS = np.array([[0, 0], [ROOM_W, 0], [ROOM_W, ROOM_H], [0, ROOM_H]], float)  # ESP32 anchors (x, y)
DEAD_BEACON = None     # fault test: a number from 0 to 3 (for example 2) switches that beacon off

# --- Unit 1: BLE signal model ---
TX_POWER = -59         # RSSI at 1 m (iBeacon "measured power"). On real hardware, calibrate with a measuring tape
N_EXP = 2.5            # path-loss exponent (open space ~2, indoor 2.5 to 4)
SIGMA = 4.0            # RSSI noise (dB) per reading
CHANNELS = 3           # BLE advertising channels 37/38/39, readings are averaged

# --- Capstone: sensor fusion ---
USE_FUSION = True      # False = dashboard shows the RSSI-only estimate
IMU_NOISE = 0.05       # IMU step noise (m)
IMU_BIAS = (0.015, -0.010)   # IMU drift per step (m) -> this is why the IMU alone is not enough

# --- Capstone: privacy controls ---
CONSENT = True         # False = tracking OFF, nothing is stored or shown
SALT_SEC = 30          # anonymous ID changes every 30 s
GRID = 0.5             # round the location to a 0.5 m grid (approximate location)
RETAIN_SEC = 60        # older data is deleted automatically
SECRET = b"change-me"  # placeholder; a real project keeps the key out of the code
PHONE_MAC = "AA:BB:CC:11:22:33"

rng = np.random.default_rng(7)   # same seed = same result (repeatable test)

# ======================= UNIT 2: which beacons are working =======================
alive = [i for i in range(len(BEACONS)) if i != DEAD_BEACON]
B = BEACONS[alive]               # trilateration needs at least 3 beacons

# ======================= UNIT 1: BLE RSSI model =======================
def rssi_at(pos):
    """RSSI (dBm) of each beacon at position 'pos', with noise."""
    d = np.maximum(np.linalg.norm(B - pos, axis=1), 0.1)
    clean = TX_POWER - 10 * N_EXP * np.log10(d)               # log-distance path loss
    noise = rng.normal(0, SIGMA, (CHANNELS, len(d)))           # separate noise for each channel
    return (clean + noise).mean(axis=0)                        # average of 3 channels

def rssi_to_dist(rssi):
    """Get the distance (m) back from the RSSI."""
    return 10 ** ((TX_POWER - rssi) / (10 * N_EXP))

# ======================= UNIT 1/3: location-estimation methods =======================
def trilaterate(d):
    """Least-squares trilateration (3+ beacons)."""
    A = 2 * (B[1:] - B[0])
    b = d[0] ** 2 - d[1:] ** 2 + (B[1:] ** 2).sum(1) - (B[0] ** 2).sum()
    pos = np.linalg.lstsq(A, b, rcond=None)[0]
    return np.clip(pos, [0, 0], [ROOM_W, ROOM_H])             # keep the answer inside the room

def weighted_centroid(d):
    """Give nearer beacons more weight."""
    w = 1 / np.maximum(d, 0.1) ** 2
    return (w[:, None] * B).sum(0) / w.sum()

# ======================= Virtual person: true path (ground truth) =======================
T = 120                                                        # 120 samples = 120 sec
t = np.arange(T)
ang = 2 * np.pi * 2 * t / T                                    # 2 rounds of the room
true = np.c_[ROOM_W / 2 + 2.6 * np.cos(ang), ROOM_H / 2 + 2.0 * np.sin(ang)]

tri, wc = [], []
for p in true:
    dist = rssi_to_dist(rssi_at(p))
    tri.append(trilaterate(dist))
    wc.append(weighted_centroid(dist))
tri, wc = np.array(tri), np.array(wc)

# ======================= CAPSTONE: IMU + sensor fusion (Kalman) =======================
step = np.diff(true, axis=0, prepend=true[:1])                 # true movement per second
imu = step + rng.normal(0, IMU_NOISE, step.shape) + np.array(IMU_BIAS)   # step measured by the IMU
imu[0] = 0
dead_reckoning = true[0] + np.cumsum(imu, axis=0)              # IMU only, so it drifts

def fuse(z, u, Q=0.02, R=1.5 ** 2):
    """z = RSSI position, u = IMU step. Q/R = how much to trust the IMU and the RSSI (variance)."""
    x, P, out = z[0].copy(), R, [z[0].copy()]
    for k in range(1, len(z)):
        x = x + u[k]; P = P + Q                                # predict: move ahead using the IMU
        K = P / (P + R)                                        # Kalman gain
        x = x + K * (z[k] - x); P = (1 - K) * P                # correct: fix it using the RSSI
        out.append(x.copy())
    return np.array(out)

fused = fuse(tri, imu)
est = fused if USE_FUSION else tri                             # this goes to the dashboard

# ======================= Accuracy table =======================
err = lambda e: np.linalg.norm(e - true, axis=1)
results = {"Trilateration (RSSI)": tri, "Weighted centroid": wc,
           "IMU only (drifts)": dead_reckoning, "Fusion (RSSI + IMU)": fused}
print(f"Beacons alive: {len(B)} | n={N_EXP} | noise={SIGMA} dB | consent={CONSENT}")
print(f"{'Method':24s} RMSE (m)")
for name, e in results.items():
    print(f"{name:24s} {np.sqrt((err(e) ** 2).mean()):6.2f}")

# ======================= CAPSTONE: privacy controls + data log =======================
def anon_id(mac, sec):
    """Changing anonymous ID: the real MAC is never stored."""
    msg = f"{mac}|{sec // SALT_SEC}".encode()
    return hmac.new(SECRET, msg, hashlib.sha256).hexdigest()[:8]

log = []
if CONSENT:
    for k in range(T):
        x, y = np.round(est[k] / GRID) * GRID                  # coarse (approximate) location
        log.append((k, anon_id(PHONE_MAC, k), x, y))
        log = [r for r in log if k - r[0] < RETAIN_SEC]        # delete old data
    with open("location_log.csv", "w", newline="") as f:       # UNIT 3: data logging
        w = csv.writer(f)
        w.writerow(["time_s", "anon_id", "x_m", "y_m"])
        w.writerows(log)
    print(f"Log saved: location_log.csv ({len(log)} rows, last {RETAIN_SEC}s only)")
else:
    print("Consent OFF -> no location stored or shown")

# ======================= UNIT 3: dashboard =======================
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13, 5.4))

ax1.set_title("Room map (live view)")
ax1.add_patch(plt.Rectangle((0, 0), ROOM_W, ROOM_H, fill=False, lw=2))
for i, (bx, by) in enumerate(BEACONS):
    off = (i == DEAD_BEACON)
    ax1.plot(bx, by, "x" if off else "^", c="gray" if off else "red", ms=11)
    ax1.annotate(f"B{i + 1}" + (" (OFF)" if off else ""), (bx, by),
                 textcoords="offset points", xytext=(6, 6), fontsize=9)
if CONSENT:
    ax1.plot(*true.T, "k-", lw=1, alpha=.5, label="True path (for testing only)")
    ax1.plot(*tri.T, ".", c="orange", alpha=.6, label="RSSI only")
    ax1.plot(*est.T, "-", c="green", lw=2, label="Dashboard estimate")
    ax1.plot(*est[-1], "o", c="green", ms=12)
    ax1.legend(loc="upper center", ncol=3, fontsize=8, bbox_to_anchor=(0.5, -0.13))
    last = log[-1]
    fig.suptitle(f"Device {last[1]}  |  approx location ({last[2]:.1f}, {last[3]:.1f}) m  |  consent ON",
                 fontsize=12)
else:
    ax1.text(ROOM_W / 2, ROOM_H / 2, "TRACKING OFF\n(no consent)", ha="center", va="center", fontsize=14)
    fig.suptitle("Consent OFF - no location stored or shown", fontsize=12)
ax1.set_xlim(-0.6, ROOM_W + 0.6); ax1.set_ylim(-0.6, ROOM_H + 0.6); ax1.set_aspect("equal")
ax1.set_xlabel("x (m)"); ax1.set_ylabel("y (m)")

ax2.set_title("Error vs time (lower is better)")
for name, e in results.items():
    ax2.plot(err(e), label=f"{name}  RMSE {np.sqrt((err(e) ** 2).mean()):.2f} m")
ax2.set_xlabel("time (s)"); ax2.set_ylabel("position error (m)"); ax2.legend(fontsize=8); ax2.grid(alpha=.3)

plt.tight_layout()
plt.savefig("dashboard.png", dpi=130)
plt.show()
