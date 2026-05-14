#!/usr/bin/env python3
import socket
import json
import time

DEVICE_PATH = "/machine/peripheral-anon/device[0]"

def read_register():
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    sock.settimeout(1)
    sock.connect("/tmp/qmp-sock")
    
    sock.recv(4096)
    sock.send(b'{"execute":"qmp_capabilities"}\r\n')
    sock.recv(4096)
    
    cmd = {
        "execute": "qom-get",
        "arguments": {"path": DEVICE_PATH, "property": "reg"}
    }
    sock.send(json.dumps(cmd).encode() + b"\r\n")
    data = sock.recv(4096)
    sock.close()
    
    resp = json.loads(data.decode())
    return resp.get("return")

last_val = None
while True:
    try:
        val = read_register()
        if val is not None:
            if val != last_val:
                print(f"Register changed: 0x{val:02x}")
                last_val = val
            else:
                print(f"Register value: 0x{val:02x}")
        else:
            print(f"Failed to read")
    except Exception as e:
        print(f"Error: {e}")
    
    time.sleep(1)
