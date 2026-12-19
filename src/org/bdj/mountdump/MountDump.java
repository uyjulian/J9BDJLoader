// SPDX-License-Identifier: MIT
// Copyright (C) Julian Uy

package org.bdj.mountdump;

import java.io.File;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.io.BufferedReader;
import java.io.FileReader;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.HashSet;
import java.util.zip.GZIPOutputStream;

import org.bdj.Console;

/* Payload that dumps out everything accessible from the JVM process. */

public class MountDump {
	public static final int PORT = 9030;
	public static final byte[] tempBuffer = new byte[1 * 1024 * 1024];

	public static void main() throws Exception {
		try {
			ServerSocket server = new ServerSocket(PORT);
			Console.log("MountDump: listening on port " + PORT);

			Socket client = server.accept();
			String clientAddr = client.getInetAddress().getHostAddress();
			int clientPort = client.getPort();
			Console.log("MountDump: client connected: " + clientAddr + ":" + clientPort);

			OutputStream output = client.getOutputStream();
			TarOutputStream tar = new TarOutputStream(new GZIPOutputStream(output));

			dump(tar, "/OS/initrd/lib");
			dump(tar, "/OS/initrd/linuxrc");
			dump(tar, "/OS/initrd/usr");
			dump(tar, "/OS/key_data");
			dump(tar, "/OS/nand_data");
			dump(tar, "/OS/bdj");
			dump(tar, "/OS/var");
			dump(tar, "/OS/usr");
			dump(tar, "/OS/bin");
			dump(tar, "/OS/sbin");
			dump(tar, "/OS/lib");
			dump(tar, "/OS/etc");
			dump(tar, "/OS/opt");
			dump(tar, "/OS/devel");

			// tar.finish();
			tar.close();
			client.close();

			server.close();
/*
			Console.log("Mounts");
			try {
				BufferedReader reader = new BufferedReader(new FileReader("/OS/proc/mounts"));
				String line = null;
				while ((line = reader.readLine()) != null) {
					Console.log(line);
				}
				reader.close();
			}
			catch (Throwable e) {
				Console.log("MountsError");
			}
			Console.log("MountsDone");
*/
/*
			Console.log("Files");
			try {
				walk("/OS/dev", 0);
			}
			catch (Throwable e) {
				Console.log("FilesError");
			}
			Console.log("FilesDone");
*/
		} catch (Throwable e) {
			Console.log(e);
		}
	}

	private static void dump(TarOutputStream tar, String dirname) {
		File dir = new File(dirname);
		dump(tar, dir);
	}

	private static void dump(TarOutputStream tar, File ff) {
		if (ff == null)
			return;
		if (ff.isFile()) {
			if (ff.canRead()) {
				try {
					Console.log("MountDump: " + ff.getAbsolutePath());
					TarEntry e = new TarEntry(ff, ff.getAbsolutePath().substring(1));
					tar.putNextEntry(e);
					FileInputStream fi = new FileInputStream(ff);
					int read;
					while ((read = fi.read(tempBuffer)) > 0) {
						tar.write(tempBuffer, 0, read);
					}
					fi.close();
					// tar.closeEntry();
				} catch (Throwable e) {
					Console.log("MountDump: error while reading " + ff.getAbsolutePath());
					Console.log(e);
				}
			} else {
				Console.log("MountDump: not allowed to read " + ff.getAbsolutePath());
			}
			return;
		}
		try {
			Console.log("MountDump: now dumping " + ff.getAbsolutePath());
			File[] fs = ff.listFiles();
			for (int i = 0; i < fs.length; i++) {
				File f = fs[i];
				dump(tar, f);
			}
		} catch (Throwable e) {
			Console.log("MountDump: error while listing " + ff.getAbsolutePath());
			Console.log(e);
		}
	}

    public static void walk(String path, int depth)
    {
        File root = new File(path);
        File[] list = root.listFiles();

        if (list == null) return;

        for (int i = 0; i < list.length; i++)
        {
        	File f = list[i];
        	try
        	{
	            if (f.isDirectory())
	            {
	            	try
	            	{
		            	if (depth <= 1)
			                walk(f.getAbsolutePath(), depth + 1);
	            	}
			        catch(Throwable e)
			        {
			        	Console.log("WalkErr");
			        }
	                Console.log("Dir:" + f.getAbsoluteFile());
	            }
	            else
	            {
	                Console.log("File:" + f.getAbsoluteFile());
	            }
        	}
	        catch(Throwable e)
	        {
	        	Console.log("InfErr");
	        }

        }
    }
}
