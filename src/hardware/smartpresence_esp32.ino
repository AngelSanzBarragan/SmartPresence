#include <WiFi.h>
#include <HTTPClient.h>
#include <SPI.h>
#include <MFRC522.h>

//configuración de red y backend
const char* WIFI_SSID = "SSID wifi nombre";
const char* WIFI_PASS = "Contraseña wifi";

//ip local del PC se marca con XX para no subir las credenciales reales
const char* API_URL = "http://192.168.1.XX:8080/fichaje";

//pines del esp32
#define SS_PIN 5 //Pin SDA/SS del lector MFRC522
#define RST_PIN 22 //Pin RST del lector MFRC522
#define LED_VERDE 26 //Fichaje correcto (200 OK)
#define LED_ROJO 27 //Tarjeta no registrada (404)

MFRC522 rfid(SS_PIN, RST_PIN);

void setup(){
    Serial.begin(115200);

    //configurar LEDs como salida y asegurarnos de que empiecen apagados
    pinMode(LED_VERDE, OUTPUT);
    pinMode(LED_ROJO, OUTPUT);
    digitalWrite(LED_VERDE, LOW);
    digitalWrite(LED_ROJO, LOW);

    //iniciar bus SPI y lector RFID
    SPI.begin();
    rfid.PCD_Init();
    Serial.println("[RFID] Lector MFRC522 listo.");

    //conectar al Wi-Fi
    Serial.print("[WIFI] Conectando a ");
    Serial.println(WIFI_SSID);
    WiFi.begin(WIFI_SSID, WIFI_PASS);

    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }

    Serial.println("\n[WIFI] Conectado. IP del ESP32: " + WiFi.localIP().toString());
}

//se ejecuta constantemente esperando tarjetas
void loop() {
    //esperar a que se acerque una tarjeta RFID
    if (!rfid.PICC_IsNewCardPresent() || !rfid.PICC_ReadCardSerial()) {
        delay(100);
        return;
    }

    //leer el UID en formato hexadecimal mayúsculas (ej: "1234ABCD")
    String uidTarjeta = "";
    for (byte i = 0; i < rfid.uid.size; i++) {
        if (rfid.uid.uidByte[i] < 0x10) {
            uidTarjeta += "0";
        }
        uidTarjeta += String(rfid.uid.uidByte[i], HEX);
    }
    uidTarjeta.toUpperCase();

    Serial.println("\n[RFID] Tarjeta detectada: " + uidTarjeta);

    //enviar petición HTTP POST al backend Spring Boot
    enviarFichaje(uidTarjeta);

    //detener lectura actual y esperar 2s para evitar dobles fichajes
    rfid.PICC_HaltA();
    rfid.PCD_StopCrypto1();
    delay(2000);
}

//enviar una petición HTTP POST con el JSON {"uidTarjeta"} a Spring Boot
void enviarFichaje(String uidTarjeta) {
    if (WiFi.status() != WL_CONNECTED) {
        Serial.println("[ERROR] Sin conexión Wi-Fi.");
        parpadearLed(LED_ROJO, 3);
        return;
    }

    HTTPClient http;
    http.begin(API_URL);
    http.addHeader("Content-Type", "application/json");

    String payload = "{\"uidTarjeta\":\"" + uidTarjeta + "\"}";
    int httpCode = http.POST(payload);

    if (httpCode == 200) {
        Serial.println("[API 200 OK] Fichaje registrado:");
        Serial.println(http.getString());
        parpadearLed(LED_VERDE, 1);
    } else if (httpCode == 404) {
        Serial.println("[API 404] Tarjeta no registrada en el sistema.");
        parpadearLed(LED_ROJO, 2);
    } else {
        Serial.printf("[ERROR HTTP] Código: %d\n", httpCode);
        parpadearLed(LED_ROJO, 3);
    }

    http.end();
}

//funcion auxiliar para hacer parpadear un LED un número concreto de veces
void parpadearLed(int pin, int veces) {
    for (int i = 0; i < veces; i++) {
        digitalWrite(pin, HIGH);
        delay(350);
        digitalWrite(pin, LOW);
        delay(200);
    }
}
