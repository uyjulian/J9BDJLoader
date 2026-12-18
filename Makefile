# Makefile cheat sheet:
# https://www.gnu.org/software/make/manual/html_node/Automatic-Variables.html

all: build/j9bdjloader.iso build/mountdump.jar

# Known-good JDK packages for Linux
# Source: https://github.com/adoptium/temurin8-binaries/releases

ARCH := $(shell uname -m)
ifeq ($(ARCH),aarch64)
	JDK8_PACKAGE  := build/thirdparty/OpenJDK8U-jdk_aarch64_linux_hotspot_8u462b08.tar.gz
	JDK8_PACKAGE_URL := https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/OpenJDK8U-jdk_aarch64_linux_hotspot_8u462b08.tar.gz
else ifeq ($(ARCH),x86_64)
	JDK8_PACKAGE  := build/thirdparty/OpenJDK8U-jdk_x64_linux_hotspot_8u462b08.tar.gz
	JDK8_PACKAGE_URL := https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/OpenJDK8U-jdk_x64_linux_hotspot_8u462b08.tar.gz
else
	$(error Unknown ARCH "$(ARCH)")
endif

$(JDK8_PACKAGE):
	mkdir -p $(dir $@)
	curl -o $@ -LC - $(JDK8_PACKAGE_URL)

build/thirdparty/bd-tools/bcprov-jdk15-137.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/bcprov-jdk15-137.jar

build/thirdparty/bd-tools/jdktools.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/jdktools.jar

build/thirdparty/bd-tools/security.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/security.jar

build/thirdparty/bd-tools/bdjo.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/bdjo.jar

build/thirdparty/bd-tools/id.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/id.jar

build/thirdparty/bd-tools/index.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/index.jar

build/thirdparty/bd-tools/movieobject.jar:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-tools/movieobject.jar

build/thirdparty/bd-stubs/interactive.zip:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/thirdparty/bd-stubs/interactive.zip

build/bd-metadata/OpenSans-Regular.otf:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/build/bd-metadata/OpenSans-Regular.otf

build/bd-metadata/banner.jpg:
	mkdir -p $(dir $@)
	curl -o $@ -LC - https://github.com/uyjulian/BlueLoader/raw/5b7d73b67b52944d5dc61df0f7738d23f10bb7d3/build/bd-metadata/banner.jpg

# JDK8 is required for almost every part of the process

JDK8  := build/jdk8
JAVA8 := $(JDK8)/bin/java
$(JAVA8): $(JDK8_PACKAGE)
	mkdir -p $(dir $@)
	tar -xf $< -C $(JDK8) --strip-components=1
	touch $@

# A Linux port of NetBSD makefs is used to create the final UDF-format ISO image

MAKEFS := build/makefs
MAKEFS_SOURCES := $(wildcard thirdparty/makefs/* thirdparty/makefs/udf/*)
$(MAKEFS): $(MAKEFS_SOURCES)
	$(MAKE) -C thirdparty/makefs
	mkdir -p $(dir $(MAKEFS))
	mv thirdparty/makefs/makefs $(MAKEFS)

# BD-J JAR files need to be signed with BDSigner

BDTOOLS  := build/thirdparty/bd-tools
SECCPATH := $(BDTOOLS)/security.jar:$(BDTOOLS)/bcprov-jdk15-137.jar:$(BDTOOLS)/jdktools.jar
KEYSTORE := thirdparty/bd-certificates/keystore.store
BDSIGNER := $(JAVA8) -cp $(SECCPATH) net.java.bd.tools.security.BDSigner -keystore $(KEYSTORE)

# MainXlet is the initial Xlet that the target device loads. It always lives on the Blu-ray disc.

CPATH  := build/thirdparty/bd-stubs/interactive.zip
JFLAGS := -Xlint:all -Xlint:-static -Xlint:-serial -Xlint:-options -source 1.3 -target 1.3

LOADER_DSTDIR  := build/j9bdjloader
LOADER_BD_PERM := org/bdj/bluray.MainXlet.perm
LOADER_SOURCES += org/bdj/MainXlet.java
LOADER_SOURCES += org/bdj/Console.java
LOADER_SOURCES += org/bdj/TextConsole.java
LOADER_SOURCES += org/bdj/TextBox.java
LOADER_SOURCES += org/bdj/RemoteConsole.java
LOADER_SOURCES += org/bdj/RemoteLoader.java
LOADER_SOURCES += com/bdjb/Exploit.java
LOADER_SOURCES += com/bdjb/ExploitInterface.java
LOADER_SOURCES += com/bdjb/ExploitKeyStore.java
LOADER_SOURCES += com/bdjb/Payload.java
LOADER_SOURCES += com/bdjb/PayloadClassLoader.java

build/j9bdjloader.jar: $(JAVA8) $(subst :, ,$(CPATH)) $(subst :, ,$(SECCPATH)) $(addprefix src/,$(LOADER_SOURCES)) src/$(LOADER_BD_PERM)
	mkdir -p $(LOADER_DSTDIR)
	mkdir -p $(LOADER_DSTDIR)/$(dir $(LOADER_BD_PERM))
	cp src/$(LOADER_BD_PERM) $(LOADER_DSTDIR)/$(LOADER_BD_PERM)
	$(JDK8)/bin/javac -d $(LOADER_DSTDIR) -sourcepath src $(JFLAGS) -cp $(CPATH) $(addprefix src/,$(LOADER_SOURCES))
	$(JDK8)/bin/javac $(JFLAGS) -sourcepath src src/com/bdjb/PayloadClassLoaderSerializer.java src/com/bdjb/PayloadClassLoader.java && $(JDK8)/bin/java -classpath src com.bdjb.PayloadClassLoaderSerializer $(LOADER_DSTDIR)/com/bdjb/PayloadClassLoader.ser
	$(JDK8)/bin/jar cf $@ -C $(LOADER_DSTDIR) .
	$(BDSIGNER) $@
	-rm META-INF/SIG-BD00.RSA
	-rm META-INF/SIG-BD00.SF
	-rmdir META-INF

# Payload to dump out mounts to the network

MOUNTDUMP_DSTDIR   := build/mountdump
MOUNTDUMP_CPATH    := $(CPATH):build/j9bdjloader.jar
MOUNTDUMP_MANIFEST := org/bdj/mountdump/manifest.txt
MOUNTDUMP_SOURCES  += org/bdj/mountdump/MountDump.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/Octal.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/TarConstants.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/TarEntry.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/TarHeader.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/TarOutputStream.java
MOUNTDUMP_SOURCES  += org/bdj/mountdump/TarUtils.java

build/mountdump.jar: $(JAVA8) $(subst :, ,$(MOUNTDUMP_CPATH)) build/j9bdjloader.jar $(addprefix src/,$(MOUNTDUMP_SOURCES)) $(addprefix src/,$(MOUNTDUMP_MANIFEST))
	mkdir -p $(MOUNTDUMP_DSTDIR)
	$(JDK8)/bin/javac -d $(MOUNTDUMP_DSTDIR) -sourcepath src $(JFLAGS) -cp $(MOUNTDUMP_CPATH) $(addprefix src/,$(MOUNTDUMP_SOURCES))
	$(JDK8)/bin/jar cmvf $(addprefix src/,$(MOUNTDUMP_MANIFEST)) $@ -C $(MOUNTDUMP_DSTDIR) .

.PHONY: send-mountdump
# Usage: HOST=192.168.x.x make send-mountdump
send-mountdump: build/mountdump.jar
	cat build/mountdump.jar | netcat $(HOST) 9025 -q0

# Assemble the Blu-ray disc

DISC      := build/disc
BD_JO     := $(DISC)/BDMV/BDJO/00000.bdjo
BD_JAR    := $(DISC)/BDMV/JAR/00000.jar
BD_FONT   := $(DISC)/BDMV/AUXDATA/00000.otf
BD_FNTIDX := $(DISC)/BDMV/AUXDATA/dvb.fontindex
BD_META   := $(DISC)/BDMV/META/DL/bdmt_eng.xml
BD_BANNER := $(DISC)/BDMV/META/DL/banner.jpg
BD_INDEX  := $(DISC)/BDMV/index.bdmv
BD_MVOBJ  := $(DISC)/BDMV/MovieObject.bdmv
BD_ID     := $(DISC)/CERTIFICATE/id.bdmv
BD_ACRT   := $(DISC)/CERTIFICATE/app.discroot.crt
BD_BCRT   := $(DISC)/CERTIFICATE/bu.discroot.crt
BD_STREAM := $(DISC)/BDMV/STREAM
BD_CLIPINF := $(DISC)/BDMV/CLIPINF
BD_PLAYLIST := $(DISC)/BDMV/PLAYLIST
BD_ALL    := $(BD_JO) $(BD_JAR) $(BD_FONT) $(BD_FNTIDX) $(BD_META) $(BD_BANNER) \
             $(BD_INDEX) $(BD_MVOBJ) $(BD_ID) $(BD_ACRT) $(BD_BCRT) \
             $(BD_STREAM) $(BD_CLIPINF) $(BD_PLAYLIST)

# Create directories
$(DISC): $(sort $(dir $(BD_ALL)))
$(sort $(dir $(BD_ALL))):
	mkdir -p $(dir $(BD_ALL))

# Create empty directories. Otherwise, phoneME based runtime will hang and watchdog reboot
$(BD_STREAM): $(DISC)
	mkdir -p $@

$(BD_CLIPINF):  $(DISC)
	mkdir -p $@

$(BD_PLAYLIST):  $(DISC)
	mkdir -p $@

# bdjo.xml/00000.bdjo tells the Blu-ray player which Xlet subclass to load
$(BD_JO): bd-metadata/bdjo.xml $(DISC) $(JAVA8) build/thirdparty/bd-tools/bdjo.jar
	$(JAVA8) -jar build/thirdparty/bd-tools/bdjo.jar $< $@

# Signed JAR containing the application Xlet
$(BD_JAR): build/j9bdjloader.jar $(DISC)
	cp $< $@

# There needs to be at least one font file on the disc, if I understand correctly
$(BD_FONT): build/bd-metadata/OpenSans-Regular.otf $(DISC)
	cp $< $@
$(BD_FNTIDX): bd-metadata/dvb.fontindex $(DISC)
	cp $< $@

# Metadata about the disc, including user-visible name and banner
$(BD_META): bd-metadata/bdmt_eng.xml $(DISC)
	cp $< $@
$(BD_BANNER): build/bd-metadata/banner.jpg $(DISC)
	cp $< $@

# Blu-ray index that points the player towards MovieObject
$(BD_INDEX): bd-metadata/index.xml $(DISC) $(JAVA8) build/thirdparty/bd-tools/index.jar
	$(JAVA8) -jar build/thirdparty/bd-tools/index.jar $< $@

# Blu-ray movie object that somehow tells the player to run the BD-J xlet? Extremely cursed
$(BD_MVOBJ): bd-metadata/movieobject.xml $(DISC) $(JAVA8) build/thirdparty/bd-tools/movieobject.jar
	$(JAVA8) -jar build/thirdparty/bd-tools/movieobject.jar $< $@

# Just an orgId really, needs to match bdjo and perm
$(BD_ID): bd-metadata/id.xml $(DISC) $(JAVA8) build/thirdparty/bd-tools/id.jar
	$(JAVA8) -jar build/thirdparty/bd-tools/id.jar $< $@

# Certificates are taken from BDJ-SDK, need to match the keystore
$(BD_ACRT): thirdparty/bd-certificates/app.discroot.crt $(DISC)
	cp $< $@
$(BD_BCRT): thirdparty/bd-certificates/bu.discroot.crt $(DISC)
	cp $< $@

# Generate the final ISO containing the application

DISC_LABEL := J9BDJLoader

build/j9bdjloader.iso: $(MAKEFS) $(BD_ALL)
	$(MAKEFS) -m 16m -t udf -o T=bdre,v=2.50,L=$(DISC_LABEL) $@ $(DISC)

# Command that listens to the remote console
# Usage: HOST=192.168.x.x make console

.PHONY: console
console:
	netcat $(HOST) 9020

# Cleaning just means deleting the build directory

.PHONY: clean
clean:
	rm -rf build
