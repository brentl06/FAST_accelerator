import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8 << 20)
s.bind(("192.168.1.100", 5000))
s.settimeout(1)
n, t = 0, time.time()
while time.time() - t < 5:
    try: s.recvfrom(2048); n += 1
    except socket.timeout: pass
print(n, "packets in 5 s")