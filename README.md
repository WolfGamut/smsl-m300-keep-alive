# SMSL M300 Keep Alive

The S.M.S.L M300 USB DAC can go idle between sounds. When the next sound plays, the DAC takes a moment to wake up. That delay can cut off the beginning of a sound or swallow a short app notification entirely. This Windows utility sends digital silence during quiet periods so the M300 stays awake and ready for the next sound. This may work for other systems with a similarly quick to sleep sound card/DAC. I've had a few Razer laptops that this would have been useful for. 

I've used this keep-alive method with my M300 for two years with no observed adverse issues. It targets the **default Windows playback device**, so select the M300 (or main DAC) as your output before starting. It should work on other Windows setups where the M300 driver accepts the stream described below. To check your setup, leave the utility running past the idle interval that normally causes the cutoff, then play a short notification through the M300 and listen for its beginning.

## Quick start

1. Install Python 3 for Windows if needed. The utility has been tested with Python 3.11 and 3.13.
2. Download and extract the project ZIP, or clone the repository.
3. Double-click **Start.cmd**. On first use it creates a private Python environment in the project folder and installs the audio dependency. Allow the package download through your firewall if prompted.
4. Leave the playback window open. Press **Ctrl+C** in that window to stop. Buffered audio can take a few seconds to finish.

After setup, double-click the same launcher for offline use. In the startup messages, **SAKA** stands for **Silent Audio Keep Alive**.

```text
Starting SAKA...
SAKA Started
```

On shutdown it prints `Silence silenced...`.

## Start with Windows

Double-click **Start with Windows.cmd** and press **E** to enable automatic playback when you sign in. It completes first-time setup if needed and creates one shortcut in your account's Startup folder. Playback starts minimized at your next sign-in. For the current session, use **Start.cmd** if playback is not already running.

To stop the current session, open the playback window from the taskbar and press **Ctrl+C**. To turn off future launches, run **Start with Windows.cmd** again and press **D**. Disable it before deleting the project. If you move the folder, rebuild the environment as described below and enable the option again to update the shortcut.

## CPU use

A lot of work went into minimizing CPU usage on Windows 11. With the SMSL USB DAC selected, the Python process used **0.078 seconds of CPU time in 60 seconds of steady playback**, about **0.13% of one logical core** on average (Python 3.13). This measures the utility after startup. Windows audio services and driver CPU time are outside that measurement, and results will vary by system. Test system was a 10th gen Intel i9.

## How it works

The script allocates one five-second block of mono, 44.1 kHz float32 silence (882,000 bytes). It passes the same buffer to each blocking audio write, which lets the audio driver pace the loop. If the driver reports a stream error, the script waits three seconds before reopening the default output. If you change the Windows output yourself, restart the utility to select it.

## Troubleshooting

- **Python missing during setup**: Install Python with the Windows Python launcher enabled, or make the `python` command available on PATH. Run **Start.cmd** again.
- **Package download failed**: Check your firewall for a blocked Python connection, then rerun **Start.cmd**.
- **Moved the project or replaced Python**: Close the utility, rename the generated `.venv` folder, and run **Start.cmd** to rebuild it.
- **Wrong device or repeated stream errors**: Check that Windows can play audio on the M300 and that it is selected as the default output. Close any application holding the DAC exclusively, then restart the utility.

To run from PowerShell after setup:

```powershell
.\.venv\Scripts\python.exe .\SAKA_V5.py
```

You can also use your own active Python environment with `python -m pip install -r requirements.txt` followed by `python SAKA_V5.py`.

## License

[MIT](LICENSE). This is an independent project for the SMSL M300.
