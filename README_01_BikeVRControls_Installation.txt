======================================================================
                     BIKE VR CONTROLS V2.0
                      INSTALLATION GUIDE
======================================================================

Bike VR Controls is an all-in-one Lua plugin for UEVR Nightly that
converts VR controller movement into motorbike steering and headset
movement into rider tuck / upright control.

This guide explains how to install the script, configure it for the
first time, update from the older scripts and troubleshoot problems.

1. WHAT YOU NEED
----------------
- A Windows PC capable of running your game with UEVR.
- A working UEVR Nightly installation with Lua script support.
- A compatible Unreal Engine motorbike game that works with UEVR and
  uses XInput left-stick X for steering and left-stick Y for rider lean.
- A working VR headset and VR runtime.
- Two tracked VR controllers for motion steering.
- A headset alone is sufficient for the tuck feature if you prefer a
  physical sim controller for steering.

V2.0 has been user-tested successfully on the original UEVR setup.
The intended design is game-independent, but not every bike game or
UEVR configuration is guaranteed to work. RIDE 6 is the intended test
game; UEVR-compatible MotoGP titles and other games may work if their
input bindings and controller support are suitable.

2. FILES TO SHARE
-----------------
BikeVRControls.lua
    The only required plugin file.

README_01_BikeVRControls_Installation.txt
    This installation guide.

README_02_BikeVRControls_Features_and_Controls.txt
    A full guide to the features, controls and adjustable settings.

BikeVRControls.json
    An optional settings file created by the script when you select
    "Save all settings". A fresh installation does not require it.
    You can share preferences if desired, but every user must calibrate
    their own neutral riding position.

3. FIND THE GAME'S UEVR CONFIGURATION FOLDER
-------------------------------------------
1. Close the game if it is already running, or exit it before changing
   the installed Lua scripts.
2. Press Windows + R.
3. Enter the following path and press Enter:

   %APPDATA%\UnrealVRMod

4. Find the folder corresponding to the game you want to use.

   Example for RIDE 6:

   %APPDATA%\UnrealVRMod\ride6-Win64-Shipping

   The exact folder name varies by game and executable. If the folder
   does not exist, launch the game and inject UEVR once to initialise
   its game profile, then check again.

5. Open the game's "scripts" folder. If it is missing, create a folder
   named scripts directly inside the game's UEVR configuration folder.

4. INSTALL THE LUA SCRIPT
------------------------
1. Download BikeVRControls.lua.
2. Copy it into the per-game scripts folder.

   Example for RIDE 6:

   %APPDATA%\UnrealVRMod\ride6-Win64-Shipping\scripts\BikeVRControls.lua

3. Make sure the file ends in .lua, not .lua.txt. Enable file-name
   extensions in Windows Explorer if needed.
4. Start the game and inject UEVR as you normally would.
5. Open the UEVR overlay and locate the Lua/script UI. Look for the
   heading "BIKE VR CONTROLS v2.0".

If installing into another supported game, repeat these steps in that
game's own UEVR profile. Do not copy the Lua script into the game EXE
folder unless your UEVR setup specifically uses a different script
location. No original game executable or game files need replacing.

5. UPGRADING FROM PREVIOUS VERSIONS
---------------------------------
This plugin combines the earlier steering and RiderLean plugins.

Move any old steering or tuck Lua files out of the active scripts
folder (keep backups elsewhere). These may include:

- BikeMotionSteering.lua
- BikeHandlebarSteering.lua
- RiderLean.lua or renamed copies of RiderLean

IMPORTANT: Do not run the old scripts alongside BikeVRControls.lua.
They can overwrite the same XInput axes and produce conflicting input.
Other unrelated UEVR scripts can remain, provided they do not control
the same axes.

Keep your old JSON settings files where UEVR originally created them:
- BikeMotionSteering.json
- BikeHandlebarSteering.json
- RiderLean.json

If no BikeVRControls.json is present, the new script attempts to import
available old settings automatically. You can also select "Import
previous steering / RiderLean settings" in the menu. This deliberately
uses standard pose and push/pull steering after migration rather than
restoring the earlier grip-pose or height mode.

Importing or loading preferences switches both features off and clears
their neutral calibration. Recalibrate and enable each feature again.
Select "Save all settings" to retain the imported settings in the new
combined file.

6. FIRST-TIME SETUP: STEERING
----------------------------
1. Put on the headset and hold both tracked controllers as if holding
   motorcycle handlebars, facing your normal riding direction.
2. Leave "Height steering mode (original)" unchecked for the default
   push/pull mode.
3. Leave "Use grip pose (optional)" unchecked initially. The standard
   controller pose is the default.
4. Keep your hands at least 15 cm apart horizontally and centred as
   though riding straight.
5. Press F7 or select "Calibrate steering centre".
6. Press F6 or select "Turn steering ON".
7. Pull the left hand towards you and push the right hand away to
   steer left. Reverse the movement to steer right.
8. Return both hands to the calibrated position to ride straight.
9. Check the target/output percentage in the script menu.

If you prefer the earlier height-based method, turn on "Height
steering mode (original)", hold both hands level, and recalibrate
using F7. Lowering the left hand steers left; lowering the right hand
steers right. Changing the pose source also requires recalibration.

To adjust sensitivity, use the left/right full-distance sliders or
the full-left/full-right capture buttons. Lower distance values make
the steering more sensitive. If direction is reversed in your game,
use "Invert steering".

7. FIRST-TIME SETUP: RIDER TUCK
------------------------------
1. Sit or stand in your usual riding position.
2. Hold your head at the height you want to represent a neutral rider.
3. Press F9 or select "Calibrate tuck neutral".
4. Press F8 or select "Turn tuck ON".
5. Lower your head to tuck in; raise it to sit upright.
6. Check the tuck target/output percentage in the script menu.
7. Adjust full tuck and full upright distances to suit your range of
   head movement. Use "Invert tuck" if your game responds backwards.

Steering and tuck are independent. You can use either on its own, or
both together. For example, leave steering OFF when using a physical
motorbike sim rig, and turn tuck ON for hands-free rider tuck control.

8. SAVE YOUR SETTINGS
---------------------
Once comfortable with your configuration, select "Save all settings".
The script writes BikeVRControls.json using UEVR's Lua JSON storage.
Keep it in the location where UEVR created it for that game profile.

On future injections, the script attempts to load these preferences
automatically. You do not have to re-enter sensitivity, response
settings, mode selections, XInput slot or hotkeys.

The script intentionally does not save the armed/on state or neutral
room-space calibration. Both features start OFF. Recalibrate and
enable the desired features at the start of each session.

9. DEFAULT HOTKEYS
-----------------
F6   Toggle motion steering ON / OFF
F7   Calibrate steering centre
F8   Toggle rider tuck ON / OFF
F9   Calibrate tuck neutral

All four can be reassigned in the HOTKEYS section. Previously imported
or saved preferences may change these default assignments.

10. TROUBLESHOOTING
-------------------
The script does not appear:
- Check that UEVR injection and Lua support are working.
- Confirm the .lua file is in the correct per-game scripts folder.
- Check for a hidden .txt extension, duplicate scripts or Lua errors.
- Restart the game and reinject UEVR so scripts are loaded again.

Steering or tuck shows ARMED - calibrate centre:
- The feature is enabled but has no neutral position yet.
- Calibrate the affected feature using the menu button or hotkey.

Steering or tuck shows ARMED - tracking paused:
- The latest tracking sample is unavailable or unusable.
- Check that your controllers/headset are tracked, awake and connected.
- For steering, try the default standard controller pose (grip pose
  unchecked) and hold the controllers apart.
- The feature remains armed, passes through the original controller
  axis while tracking is unavailable and resumes when usable data
  returns. Recalibrate if the tracking origin has changed.

Output percentage moves, but the bike does not respond:
- Verify the game is configured for gamepad/XInput steering and/or
  rider lean on the left analogue stick.
- Check the XInput poll counters for slots 0, 1, 2 and 3.
- Select the slot the game actually uses (normally 0).
- Remove any other scripts or input tools overwriting the same axis.
- Check the game's own controller deadzone, sensitivity and bindings.

Hotkeys do not work:
- Make sure the game has keyboard focus, and try the menu buttons.
- Watch "Last key", "Presses" and "Render keyboard frames".
- Try "Direct ImGui keys (alternative keyboard mode)".
- Rebind to a different key if it conflicts with a game or UEVR key.
- Save your changes once working. Some keyboard/overlay configurations
  may still require the on-screen controls.

Ghost steering / excessive sensitivity:
- Recalibrate holding the controllers in your normal riding position.
- Increase the steering deadzone slightly.
- Increase the full-distance setting for less sensitivity.
- Increase smoothing if small hand movements make steering twitchy.
- Try the alternate height mode or, if supported, grip pose; recalibrate
  after changing either option. Standard pose is recommended first.

11. UNINSTALLATION
------------------
Close the game and move BikeVRControls.lua out of the game's scripts
folder. Restart the game and inject UEVR normally. Keep the JSON
settings as a backup or delete them if you no longer need them.

No game files are modified by this script. Only the Lua script and
its optional settings need to be removed.

For all available functions and settings, see:
README_02_BikeVRControls_Features_and_Controls.txt

======================================================================
