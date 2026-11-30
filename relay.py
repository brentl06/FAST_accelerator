import socket
rx = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
rx.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 8 << 20)
rx.bind(("192.168.1.100", 5000))
tx = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
print("listening", flush=True)
n = 0
while True:
    d, _ = rx.recvfrom(2048)
    tx.sendto(d, ("172.17.116.63", 5001))
    n += 1
    if n % 1000 == 0: print(n, flush=True)