"""The server and the clients of connections_check.sh, each in a network namespace of its own."""
import selectors
import socket
import struct
import sys
import time

PORT = 443
# Nothing listens there and the rules do not name it, so the kernel answers with a reset.
CLOSED_PORT = 444
SERVERS = {"ipv4": "192.0.2.1", "ipv6": "2001:db8:1::1"}
# The clients that hold their connections, and the ones that close each of them at once.
HOLDERS = {"ipv4": "192.0.2.2", "ipv6": "2001:db8:2::2"}
OPENERS = {"ipv4": "192.0.2.3", "ipv6": "2001:db8:3:0::2"}
SITE = [f"2001:db8:3:{network}::2" for network in range(1, 10)]
# The networks of a site that hold their connections.
HOLDING_SITE = [f"2001:db8:4:{network}::2" for network in range(3)]
# The numbers of connections.nft.
HELD_MAX = 64
SITE_HELD_MAX = 128
OPENED_MAX, OPENED_PER_SECOND = 500, 50
SITE_MAX, SITE_PER_SECOND = 4000, 400
# A dropped connection is known by no answer in this time. The kernel asks again after a second.
ANSWER_SECONDS = 0.5


def family_of(address):
    return socket.AF_INET6 if ":" in address else socket.AF_INET


def serve(families):
    selector = selectors.DefaultSelector()
    for family in families:
        listener = socket.create_server((SERVERS[family], PORT), family=family_of(SERVERS[family]), backlog=1024)
        listener.setblocking(False)
        selector.register(listener, selectors.EVENT_READ, "listener")
    while True:
        for key, _ in selector.select():
            if key.data == "listener":
                connection, _ = key.fileobj.accept()
                selector.register(connection, selectors.EVENT_READ)
            else:
                # The client closed it, with or without a reset.
                selector.unregister(key.fileobj)
                key.fileobj.close()


def connect(source, server):
    """The connection, or None when the rules refuse it."""
    connection = socket.socket(family_of(source), socket.SOCK_STREAM)
    connection.settimeout(ANSWER_SECONDS)
    connection.setsockopt(socket.SOL_SOCKET, socket.SO_LINGER, struct.pack("ii", 1, 0))
    connection.bind((source, 0))
    try:
        connection.connect((server, PORT))
        return connection
    except (ConnectionRefusedError, TimeoutError):
        connection.close()
        return None


def wait_for_path(source, server):
    """Returns when the two computers know the way to each other. IPv6 can take a second to find it."""
    for _ in range(20):
        with socket.socket(family_of(source), socket.SOCK_STREAM) as connection:
            connection.settimeout(ANSWER_SECONDS)
            connection.bind((source, 0))
            try:
                connection.connect((server, CLOSED_PORT))
            except ConnectionRefusedError:
                return
            except TimeoutError:
                pass
    sys.exit(f"connections_check: no way from {source} to {server}")


def open_until_refused(source, server, opened_max):
    for count in range(opened_max):
        connection = connect(source, server)
        if connection is None:
            return count
        connection.close()
    return opened_max


def check(name, count, least, most):
    print(f"connections_check: {name}: {count} connections, and the rules allow {least} to {most:.0f}")
    if not least <= count <= most:
        sys.exit(f"connections_check: {name} got a wrong number")


def check_family(family):
    server = SERVERS[family]
    for source in [HOLDERS[family], OPENERS[family]] + (SITE + HOLDING_SITE if family == "ipv6" else []):
        wait_for_path(source, server)
    held = [connect(HOLDERS[family], server) for _ in range(HELD_MAX + 20)]
    check(f"{family}, held", sum(connection is not None for connection in held), HELD_MAX, HELD_MAX)
    started = time.monotonic()
    count = open_until_refused(OPENERS[family], server, 2 * OPENED_MAX)
    seconds = time.monotonic() - started
    check(f"{family}, opened", count, OPENED_MAX, OPENED_MAX + OPENED_PER_SECOND * seconds + 1)
    if family == "ipv6":
        check_site(count, started)
        check_held_by_site()


def check_site(opened, started):
    """The other networks of a site whose first one opened `opened` since `started`. None of them has
    asked for all that it may, so a refusal is the site's."""
    each = OPENED_MAX - 10
    count = 0
    for source in SITE:
        count_of_network = open_until_refused(source, SERVERS["ipv6"], each)
        count += count_of_network
        if count_of_network < each:
            break
    seconds = time.monotonic() - started
    check("ipv6, opened by a site", count, SITE_MAX - opened, SITE_MAX - opened + SITE_PER_SECOND * seconds + 1)


def check_held_by_site():
    """No network of the site asks for all that it may hold, so a refusal is the site's."""
    held = [connect(source, SERVERS["ipv6"]) for source in HOLDING_SITE for _ in range(HELD_MAX - 10)]
    check("ipv6, held by a site", sum(connection is not None for connection in held), SITE_HELD_MAX, SITE_HELD_MAX)


if __name__ == "__main__":
    mode, families = sys.argv[1], sys.argv[2:]
    if mode == "serve":
        serve(families)
    for name in families:
        check_family(name)
