const { app, BrowserWindow } = require("electron");

app.whenReady().then(() => {
	const window = new BrowserWindow({
		show: false,
		webPreferences: {
			contextIsolation: false,
			nodeIntegration: true
		}
	});

	let finished = false;
	window.webContents.on("console-message", (_event, _level, message) => {
		console.log(message);
	});
	window.webContents.on("did-fail-load", (_event, code, description) => {
		console.error(description, code);
	});
	const timer = setInterval(async () => {
		if (finished) return;
		try {
			const result = await window.webContents.executeJavaScript("window.testResult");
			if (result === true) {
				finished = true;
				clearInterval(timer);
				window.destroy();
				app.exit(0);
			}
		} catch (_) {}
	}, 100);

	setTimeout(() => {
		if (!finished) {
			clearInterval(timer);
			window.destroy();
			app.exit(1);
		}
	}, 5000);

	window.loadFile(require("path").join(__dirname, "test.html"));
});
