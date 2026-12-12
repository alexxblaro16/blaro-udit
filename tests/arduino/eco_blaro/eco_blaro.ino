// Sketch de prueba de Blaro-UDIT: comprueba que el robot habla con un Arduino.
// Responde "PONG <milisegundos>" a "PING" y devuelve cualquier otra línea con "ECO: ".
// Lo usa «blaro-robot-check --serie» (criterio de aceptación RF-07).
//   arduino-cli core install arduino:avr
//   arduino-cli compile --fqbn arduino:avr:uno tests/arduino/eco_blaro
//   arduino-cli upload -p /dev/ttyACM0 --fqbn arduino:avr:uno tests/arduino/eco_blaro

String linea;

void setup() {
  Serial.begin(115200);
  pinMode(LED_BUILTIN, OUTPUT);
  Serial.println("BLARO-UDIT LISTO");
}

void loop() {
  while (Serial.available()) {
    char c = Serial.read();
    if (c == '\n' || c == '\r') {
      if (linea.length() > 0) {
        digitalWrite(LED_BUILTIN, HIGH);   // parpadeo: se ha recibido algo
        if (linea == "PING") {
          Serial.print("PONG ");
          Serial.println(millis());
        } else {
          Serial.print("ECO: ");
          Serial.println(linea);
        }
        linea = "";
        delay(30);
        digitalWrite(LED_BUILTIN, LOW);
      }
    } else {
      linea += c;
    }
  }
}
