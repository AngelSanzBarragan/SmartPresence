import json
import urllib.request 
import urllib.error
#Texto JSON, las dos sigueintes partes son para poder enviar la peticion POST al servidor Spring Boot

API_URL = "http://localhost:8080/fichaje"

TARJETAS = {
    "1": ("1234ABCD", "Ángel Sanz"),
    "2": ("TEST9999", "Mark Ruiz"),
    "3": ("NO_EXISTE", "Tarjeta desconocida (prueba 404)"),
}


def enviar_fichaje(uid_tarjeta: str) -> None:
    print(f"\n[LECTOR RFID] Leyendo tarjeta UID: {uid_tarjeta}...")
    payload = json.dumps({"uidTarjeta": uid_tarjeta}).encode("utf-8")#Convierte el diccionario en una cadena JSON y luego lo codifica en bytes para enviarlo en la solicitud POST
    req = urllib.request.Request(#Construye la petición HTTP POST con la URL, los datos y las cabeceras necesarias
        API_URL,
        data=payload,
        headers={"Content-Type": "application/json"},
        method="POST",
    )

    try:
        with urllib.request.urlopen(req, timeout=5) as response:
            datos = json.loads(response.read().decode("utf-8"))
            estado = "DENTRO" if datos.get("enElCentro") else "FUERA"
            print("==========================================")
            print("  [LED VERDE] 🟢  BEEP! Fichaje aceptado")
            print(f"  Profesor : {datos.get('profesor')}")
            print(f"  Tipo     : {datos.get('tipo')}")
            print(f"  Estado   : {estado}")
            print(f"  Hora     : {datos.get('fechaHora')}")
            print("==========================================\n")

    except urllib.error.HTTPError as e:
        cuerpo = e.read().decode("utf-8")
        try:
            error_msg = json.loads(cuerpo).get("error", cuerpo)
        except json.JSONDecodeError:
            error_msg = cuerpo
        print("==========================================")
        print(f"  [LED ROJO] 🔴  BEEP-BEEP! Error {e.code}")
        print(f"  Motivo   : {error_msg}")
        print("==========================================\n")

    except urllib.error.URLError:
        print("\n[ERROR DE CONEXIÓN] No se pudo conectar con http://localhost:8080")
        print("Comprueba que Spring Boot y Docker estén arrancados.\n")


def main() -> None:
    print("==========================================")
    print("   SMARTPRESENCE - EMULADOR ESP32 + RFID  ")
    print("==========================================")

    while True:
        print("Acerca una tarjeta simulada:")
        for clave, (uid, nombre) in TARJETAS.items():
            print(f"  [{clave}] {nombre} ({uid})")
        print("  [4] Introducir UID manualmente")
        print("  [0] Salir")

        opcion = input("\nElige una opción: ").strip()

        if opcion == "0":
            print("Cerrando emulador RFID...")
            break
        elif opcion in TARJETAS:
            uid, _ = TARJETAS[opcion]
            enviar_fichaje(uid)
        elif opcion == "4":
            uid_manual = input("Introduce el UID de la tarjeta: ").strip()
            if uid_manual:
                enviar_fichaje(uid_manual)
        else:
            print("Opción no válida.\n")


if __name__ == "__main__":
    main()