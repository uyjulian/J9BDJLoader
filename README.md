# J9BDJLoader

This is a [BD-J] application for devices that use a runtime based on IBM J9 which:

* Uses [Privilege elevation via KeyStore deserialization] vulnerability
* Starts a remote console on port 9020
* Starts a remote JAR loader on port 9025

The application is accompanied by two payloads that can be uploaded to the target device:

* mountdump: Dumps various directories visible to the JVM process as a tar.gz file over port 9030

The application is largely based on [BlueLoader].

This codebase is primarily intended for developers at the moment. It's a mostly self-contained BD-J
exmaple that should be easy to build on.

For testing, you can download the ISO and payloads from the [releases page][rel]. The ISO must be
burned to a Blu-ray disc (not a DVD) that the target can read. To send the payloads, you'll
need some software that can send/receive data over raw TCP sockets, like [netcat] or [ncat].

To use the mountdump payload, after starting J9BDJLoader on the target device:

```sh
# Launch J9BDJLoader on the target device and wait for it to show an IP address, then:
cat mountdump.jar | netcat 192.168.x.x 9025 -q0
# Retrieve the tar.gz file:
netcat 192.168.x.x 9030 > rootfs.tar.gz
```

To build the ISO and payloads locally:

```sh
git clone https://github.com/uyjulian/J9BDJLoader.git

# Tested on Ubuntu 20.04
sudo apt-get install build-essential libbsd-dev git pkg-config curl

# Will generate build/j9bdjloader.iso, build/mountdump.jar, etc.
make

# Display the debug console:
HOST=192.168.x.x make console

# Choose a newly built payload to send to the device:
HOST=192.168.x.x make send-mountdump
```

[rel]: https://github.com/uyjulian/J9BDJLoader/releases
[BlueLoader]: https://github.com/kimariin/BlueLoader
[Privilege elevation via KeyStore deserialization]: https://www.psdevwiki.com/ps3/Vulnerabilities#Privilege_elevation_via_KeyStore_deserialization
[BD-J]: https://en.wikipedia.org/wiki/BD-J
[netcat]: https://en.wikipedia.org/wiki/Netcat
[ncat]: https://nmap.org/ncat/
