// Continuity Based Data Cleaning - real-time demo (Arduino Uno + TMP36 + 1 button)
//
// Idea: check the middle reading against both of its neighbours.
//   d1 = |middle - previous|,  d2 = |middle - next|
//   d1 > L  AND  d2 > L  ->  wrong reading  ->  replace with (previous + next) / 2
// Checking the middle reading needs the next one, so the output is 1 reading late.
//
// Wiring (Tinkercad):
//   TMP36: pin1 -> 5V, pin2 (middle) -> A0, pin3 -> GND
//   Button: one leg -> D2, other leg -> GND   (uses INPUT_PULLUP, so no resistor needed)
//   LED: the Arduino's built-in LED (pin 13)

const int   sensorPin = A0;
const int   buttonPin = 2;
const int   ledPin    = 13;
const float L         = 3.0;          // limit (degree C)

float prev2 = 0, prev1 = 0, cur = 0;  // last 3 readings: oldest, middle, newest
int   count = 0;
bool  fault = false;                  // was the button pressed?
unsigned long lastTime = 0;

float readTemp() {
  float volts = analogRead(sensorPin) * 5.0 / 1023.0;
  return (volts - 0.5) * 100.0;       // TMP36 formula (for an LM35: volts * 100.0)
}

void setup() {
  Serial.begin(9600);
  pinMode(buttonPin, INPUT_PULLUP);
  pinMode(ledPin, OUTPUT);
}

void loop() {
  if (digitalRead(buttonPin) == LOW) fault = true;      // remember the button press

  if (millis() - lastTime >= 1000) {                    // one reading every second
    lastTime = millis();

    float t = readTemp();
    if (fault) { t = 252; fault = false; }              // only ONE wrong reading (fake sensor error)

    prev2 = prev1;  prev1 = cur;  cur = t;              // slide the window forward
    count++;

    if (count >= 3) {                                   // 3 readings are in
      float d1 = fabs(prev1 - prev2);                   // jump of the middle reading (from previous)
      float d2 = fabs(prev1 - cur);                     // jump of the middle reading (from next)
      bool  bad = (d1 > L) && (d2 > L);
      float cleaned = bad ? (prev2 + cur) / 2.0 : prev1;

      digitalWrite(ledPin, bad ? HIGH : LOW);           // LED on if the reading is wrong

      Serial.print("original:");  Serial.print(prev1);
      Serial.print(",cleaned:");  Serial.println(cleaned);
    }
  }
}
