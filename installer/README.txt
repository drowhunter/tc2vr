tc2vr - The Crew 2 VR
=====================

A VR mod for The Crew 2 (offline mode): stereo 3D and head tracking through
OpenXR, with menus shown on a curved screen. Project page:
https://github.com/drowhunter/tc2vr

Install
-------
1. Unzip this folder anywhere.
2. Double-click TC2VR-Setup.bat. It looks for the game in your Steam,
   Ubisoft Connect and Epic libraries. If it cannot find it, drag the game
   folder (the one with TheCrew2.exe) onto the window and press Enter.
   You can also drag the game folder onto TC2VR-Setup.bat itself.
3. Connect your headset, make sure its OpenXR runtime is running (SteamVR,
   Oculus / Meta, WMR...), and start the game as usual.

By hand: copy dinput8.dll and openxr_loader.dll next to TheCrew2.exe.

Update / uninstall
------------------
Run TC2VR-Setup.bat again and choose Reinstall or Uninstall. By hand: delete
dinput8.dll, openxr_loader.dll and tc2vr.installed from the game folder. If
another mod's dinput8.dll was there before, the installer kept it as
dinput8.dll.tc2vr-original and puts it back on uninstall.

Keys
----
F9   save each eye's image and the desktop image as BMP files
F10  toggle the desktop mirror

Troubleshooting
---------------
The mod writes tc2vr.log next to TheCrew2.exe.
  "hooks: camera=1 present=1"        the mod is active
  "unsupported TheCrew2.exe build"   this game version is not supported yet;
                                     the mod stays inactive
  "xr: headset found"                the OpenXR runtime and headset were found

Built and tested against one Steam build of the game. Other builds are
detected and the mod disables itself.

Licenses: see THIRD_PARTY_NOTICES.txt and the licenses folder.
