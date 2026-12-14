#!/usr/bin/env python3
"""arduino-falso.py · Arduino simulado para probar el perfil Robot sin hardware.

Responde igual que el sketch tests/arduino/eco_blaro: «PONG <ms>» a «PING» y «ECO: <línea>»
a cualquier otra línea. Se conecta al puerto serie de una VM de VirtualBox expuesto por TCP
(modo «tcpserver»); dentro de la VM ese puerto es /dev/ttyS1.

Uso (lo lanza tools/probar-robot.ps1):
    python tools/arduino-falso.py --puerto 2323 [--registro out/arduino-falso.log]

Solo usa la librería estándar. Termina con Ctrl+C o cuando la VM se apaga y no vuelve.
"""
import argparse
import re
import socket
import sys
import time


# El firmware UEFI de VirtualBox escribe su consola (borrados de pantalla, «ESC[2J»...) en todos
# los puertos serie al arrancar. Un Arduino real no lo vería, porque se reinicia al abrir el
# puerto y empieza con el búfer vacío; el simulado descarta esas secuencias para comportarse igual.
ESCAPES = re.compile(r"\x1b\[[0-9;=?]*[A-Za-z]")


def responder(linea: str, inicio: float) -> bytes:
    """Lo mismo que hace loop() en eco_blaro.ino."""
    if linea == "PING":
        return f"PONG {int((time.monotonic() - inicio) * 1000)}\r\n".encode()
    return f"ECO: {linea}\r\n".encode()


def atender(con: socket.socket, registro) -> None:
    inicio = time.monotonic()
    con.sendall(b"BLARO-UDIT LISTO\r\n")  # setup() del sketch
    resto = b""
    while True:
        datos = con.recv(256)
        if not datos:
            return
        resto += datos
        while True:
            corte = min((i for i in (resto.find(b"\n"), resto.find(b"\r")) if i >= 0), default=-1)
            if corte < 0:
                break
            linea, resto = resto[:corte].decode(errors="replace"), resto[corte + 1:]
            linea = ESCAPES.sub("", linea).strip()
            if not linea:
                continue
            respuesta = responder(linea, inicio)
            con.sendall(respuesta)
            print(f"{time.strftime('%H:%M:%S')} <- {linea!r}  -> {respuesta.decode().strip()!r}",
                  file=registro, flush=True)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--puerto", type=int, default=2323)
    ap.add_argument("--registro", default="")
    ap.add_argument("--minutos", type=float, default=30, help="tiempo máximo en marcha")
    a = ap.parse_args()
    registro = open(a.registro, "a", encoding="utf-8") if a.registro else sys.stdout
    fin = time.monotonic() + a.minutos * 60
    print(f"{time.strftime('%H:%M:%S')} Arduino simulado esperando a {a.host}:{a.puerto}",
          file=registro, flush=True)
    while time.monotonic() < fin:
        try:
            with socket.create_connection((a.host, a.puerto), timeout=5) as con:
                con.settimeout(None)
                print(f"{time.strftime('%H:%M:%S')} conectado al puerto serie de la VM",
                      file=registro, flush=True)
                atender(con, registro)
        except OSError:
            time.sleep(2)  # la VM aún no está encendida o se ha reiniciado
    return 0


if __name__ == "__main__":
    sys.exit(main())
