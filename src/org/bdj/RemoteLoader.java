// SPDX-License-Identifier: MIT
// Copyright (C) 2025 Gezine - BD-JB-1250
// Copyright (C) 2025 Kimari

package org.bdj;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.lang.reflect.Method;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.URL;
import java.net.URLClassLoader;
import java.util.jar.Attributes;
import java.util.jar.JarFile;
import java.util.jar.Manifest;

public class RemoteLoader extends Thread {
	private InetAddress localhost;
	private int port;
	private String tmppath;

	public RemoteLoader(InetAddress localHost, int port, String tmppath) {
		super();
		this.localhost = localHost;
		this.port = port;
		this.tmppath = tmppath;
	}

	private ServerSocket server;

	public void run() {
		try {
			server = new ServerSocket(port);
			String name = (localhost != null) ? localhost.getHostName() : "";
			String addr = (localhost != null) ? localhost.getHostAddress() : "";
			Console.log("Remote JAR loader listening on " + name + ":" + port);
			if (!name.equals(addr)) {
				Console.log("Remote JAR loader listening on " + addr + ":" + port);
			}

			while (true) {
				Socket client = server.accept();
				String clientAddr = client.getInetAddress().getHostAddress();
				int clientPort = client.getPort();
				Console.log("Remote loader client connected: " + clientAddr + ":" + clientPort);

				File payload = null;
				try
				{
					payload = File.createTempFile("payload", ".jar", (this.tmppath != null) ? new File(this.tmppath) : null);
					payload.deleteOnExit();
				}
				catch (Throwable tte)
				{

				}

				try {
					InputStream input = client.getInputStream();
					FileOutputStream output = (payload != null) ? new FileOutputStream(payload) : null;

					byte[] buffer = new byte[8192];
					int read = 0, total = 0;
					while ((read = input.read(buffer)) != -1) {
						if (output != null)
							output.write(buffer, 0, read);
						total += read;
						Console.log("Transfer: received " + total + " bytes");
					}
					if (output != null)
						output.close();

					Manifest manifest = null;
					if (payload != null)
					{
						JarFile jar = new JarFile(payload);
						manifest = jar.getManifest();
						jar.close();

						if (manifest == null) {
							throw new Exception("No manifest found in JAR");
						}
					}

					String payloadClassName = (manifest != null) ? manifest.getMainAttributes().getValue(Attributes.Name.MAIN_CLASS) : null;
					if (payloadClassName == null) {
						payloadClassName = "org.bdj.payload.Payload";
					}
					
					ClassLoader bcl;
					try
					{
						ClassLoader parentLoader = RemoteLoader.class.getClassLoader();
						ClassLoader bypassRestrictionsLoader = new URLClassLoader(new URL[0], parentLoader) {
							protected Class loadClass(String name, boolean resolve) throws ClassNotFoundException {
								if (name.startsWith("java.nio") || name.startsWith("javax.security.auth") ||
									name.startsWith("javax.net.ssl"))
								{
									return findSystemClass(name);
								}
								return super.loadClass(name, resolve);
							}
						};
						URL url = payload.toURL();
						bcl = new URLClassLoader(new URL[]{url}, bypassRestrictionsLoader);
					}
					catch (Throwable e)
					{
						bcl = RemoteLoader.class.getClassLoader();
					}
					Class payloadClass = bcl.loadClass(payloadClassName);

					// Expected signature: void main()
					Method main = payloadClass.getMethod("main", new Class[]{});

					Console.log("Running: " + payloadClassName + ".main()");
					main.invoke(null, new Object[]{});

					Console.log("Finished running JAR payload with no errors");
				} catch (Throwable e) {
					Console.log(e);
				}

				payload.delete();
			}
		} catch (Throwable e) {
			Console.log(e);
		}
	}
}
