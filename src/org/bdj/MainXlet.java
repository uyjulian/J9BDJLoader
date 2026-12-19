// SPDX-License-Identifier: MIT
// Copyright (C) 2025 Kimari

package org.bdj;

import java.awt.BorderLayout;
import java.awt.Frame;
import java.net.InetAddress;

import javax.tv.xlet.Xlet;
import javax.tv.xlet.XletContext;

import org.havi.ui.HScene;
import org.havi.ui.HSceneFactory;

import com.bdjb.Exploit;
import java.io.File;

public class MainXlet implements Xlet {
	public HScene scene = null;

	// FIXME: Disable text console since it does more harm than good
	// public TextConsole textConsole = new TextConsole();

	public TextBox textBox = new TextBox();

	private XletContext myCtx = null;

	public void initXlet(XletContext ctx) {
		textBox.set("https://github.com/uyjulian/J9BDJLoader");
		if (!Exploit.init())
		{
			Console.log("Escape sandbox NG");
			textBox.add("Escape sandbox NG");
		}
		else
		{
			Console.log("Escape sandbox OK");
			textBox.add("Escape sandbox OK");
		}
		this.myCtx = ctx;

		scene = HSceneFactory.getInstance().getDefaultHScene();
		// scene.add(textConsole, BorderLayout.CENTER);
		scene.add(textBox, BorderLayout.CENTER);
		scene.validate();
	}

	public void startXlet() {
		// textConsole.setVisible(true);
		textBox.setVisible(true);
		scene.setVisible(true);
		scene.repaint();

		// getLocalHost can fail if called from two threads at the same time, apparently?
		InetAddress localhost = null;
		String name = "";
		String addr = "";
		try {
			try {
				localhost = InetAddress.getLocalHost();
			} catch (Exception e) {
				localhost = InetAddress.getLoopbackAddress();
				Console.log(e);
			}
			name = localhost.getHostName();
			addr = localhost.getHostAddress();
		} catch (Exception e) {
			Console.log(e);
		}


		try {
			final int port = 9020;
			RemoteConsole remoteConsole = new RemoteConsole(localhost, port);
			remoteConsole.start();
			if (name.equals(addr)) {
				textBox.add("Console: " + name + ":" + port);
			} else {
				textBox.add("Console: " + name + ":" + port + " / " + addr + ":" + port);
			}
		} catch (Throwable e) {
			Console.log(e);
			textBox.set(e);
		}

		try {
			final int port = 9025;
			String tmppath = System.getProperty("bluray.bindingunit.root") + File.separator + this.myCtx.getXletProperty("dvb.org.id");
			File tmpfile = null;
			try
			{
				tmpfile = File.createTempFile("tmpfile", ".tmp");
				tmppath = null;
			}
			catch (Throwable e)
			{
				try
				{
					tmpfile = File.createTempFile("tmpfile", ".tmp", new File(tmppath));
				}
				catch (Throwable e1)
				{

				}
			}
			if (tmpfile != null)
				tmpfile.delete();
			RemoteLoader remoteLoader = new RemoteLoader(localhost, port, tmppath);
			remoteLoader.start();
			if (name.equals(addr)) {
				textBox.add("Loader: " + name + ":" + port);
			} else {
				textBox.add("Loader: " + name + ":" + port + " / " + addr + ":" + port);
			}
			if (name.equals("localhost") || name.equals("127.0.0.1")) {
				textBox.add("Check settings for external IP address");
			}
		} catch (Throwable e) {
			Console.log(e);
			textBox.set(e);
		}
	}

	public void pauseXlet() {}
	public void destroyXlet(boolean unconditional) {
		this.myCtx = null;
	}
}
