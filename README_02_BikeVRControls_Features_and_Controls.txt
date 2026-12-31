======================================================================
                     BIKE VR CONTROLS V2.0
                    FEATURES & CONTROLS GUIDE
======================================================================

1. OVERVIEW
-----------
Bike VR Controls V2.0 is an all-in-one Lua plugin designed for UEVR
Nightly and compatible motorbike games.

It converts VR controller movement and VR headset height into Xbox
controller-style analogue inputs through UEVR's XInput callback.

FEATURE                       EMULATED INPUT
Motion steering                Left analogue stick X (LX)
Rider tuck / upright           Left analogue stick Y (LY)

When active and calibrated, each feature replaces only its own axis.
When inactive or waiting for valid tracking/calibration, the original
input for that axis passes through. The script does not change the
right stick, triggers, throttle, brake or controller buttons.

Both features can be enabled independently, so you can use motion
steering and tuck together, either feature on its own, or neither.

2. MOTION STEERING - X AXIS
---------------------------
There are two selectable steering methods.

A. HANDLEBAR PUSH/PULL STEERING (DEFAULT)

This works like turning motorcycle handlebars:
- Both hands aligned at the calibrated centre: 0% steering.
- Pull left hand back / push right hand forward: steer left.
- Pull right hand back / push left hand forward: steer right.
- The farther the relative push/pull movement, the larger the input.

The script calculates the relative fore/aft difference in the
calibrated riding direction. Moving both hands forwards together,
backwards together, or up/down together does not itself cause steering.
Vertical hand movement is ignored in this mode. Turning your head does
not redefine the calibrated riding direction.

Use F7 or "Calibrate steering centre" while holding the controllers
straight, at least 15 cm apart horizontally, to define your centre.
If you move to a different seating direction or reset the VR tracking
origin, recalibrate the centre.

B. CONTROLLER HEIGHT STEERING (ALTERNATIVE)

Enable "Height steering mode (original)" and recalibrate.
- Both controllers at their calibrated relative heights: 0%.
- Left controller lower: steer left.
- Right controller lower: steer right.

The height difference determines the amount of steering. Moving both
hands vertically by the same amount does not itself change steering.
This mode behaves more like a tilted steering wheel and was the
original steering method.

C. STANDARD POSE / GRIP POSE

Standard pose is the default and is recommended initially.
"Use grip pose (optional)" requests the controller grip pose when
supported by the UEVR/runtime API. This may improve handling for some
controller orientations, but it is hardware/runtime dependent.
If the grip pose is unavailable, select the standard pose instead.
Both modes use controller position, not wrist rotation directly.
Recalibrate after any change to steering mode or pose source.

3. RIDER TUCK - Y AXIS
----------------------
This combines the functionality of the earlier RiderLean Lua plugin.

The script measures the vertical position of your VR headset relative
to your neutral riding height.

- Neutral head height: 0% Y-axis.
- Lower your head: gradually increases positive Y (tuck in).
- Raise your head: gradually increases negative Y (sit upright).
- Returning to the calibrated height centres the input.

Full tuck and upright distances are adjustable independently. You can
make a small head movement reach 100% input without needing to exaggerate
your movement. If the game uses the opposite Y-axis convention,
enable "Invert tuck".

This is an analogue-input emulator, not a direct rider-animation or
physics modification. The game decides what the Y-axis actually does.

4. ENABLE / DISABLE AND CALIBRATION
----------------------------------
Steering and tuck each have their own ON/OFF and calibration buttons:

- Turn steering ON / OFF
- Calibrate steering centre
- Turn tuck ON / OFF
- Calibrate tuck neutral

Both features start OFF when the script loads. You may arm a feature
before calibrating; it will not override the gamepad until it has
valid tracking and its own neutral calibration.

Calibration requires the relevant device tracking to be available.
Calibrating while a feature is ON resets its current output to centre.

5. FULL-RANGE CALIBRATION
-------------------------
Each feature supports independent full-range capture buttons.

STEERING
- Calibrate steering centre first.
- Move your hands to the desired maximum left position and select
  "Capture full left steering".
- Move to the maximum right position and select
  "Capture full right steering".

TUCK
- Calibrate tuck neutral first.
- Move your head down to the desired maximum tuck and select
  "Capture full tuck".
- Raise your head to the desired upright position and select
  "Capture full upright".

The capture buttons use the latest tracking sample and update the
corresponding full-distance setting. Move far enough outside the
deadzone to capture a usable range. Captured distances are capped at
100 cm. If you cannot reach the button while holding the position,
adjust the relevant distance slider manually instead.

6. STEERING SETTINGS
---------------------
Default push/pull steering, standard tracking pose, XInput slot 0.

SETTING                         DEFAULT     FUNCTION
Left full distance              15 cm       Distance for full left
Right full distance             15 cm       Distance for full right
Steering deadzone               1 cm        Ignore small movements
Steering smoothing              60 ms       Smooth tracking response
Steering response curve         1.00        Adjust sensitivity curve
Steering maximum                100%        Limit maximum X output
Invert steering                 OFF         Reverse direction
Height steering mode            OFF         Use height difference
Use grip pose                   OFF         Optional grip position API

Adjustable ranges:
- Full left/right distances: deadzone + 0.5 cm to 100 cm.
- Deadzone: 0 to 10 cm, constrained below both full distances.
- Smoothing: 0 to 300 ms.
- Response curve: 0.40 to 3.00.
- Maximum output: 10% to 100%.

Reset steering response restores the default left/right distances,
deadzone, smoothing, curve, maximum output and inversion. It does not
change the steering mode, pose source, hotkeys or XInput slot.

7. TUCK SETTINGS
----------------
SETTING                         DEFAULT     FUNCTION
Full tuck distance              20 cm       Head drop for full tuck
Full upright distance           10 cm       Head rise for full upright
Tuck deadzone                   2 cm        Ignore small movements
Tuck smoothing                  80 ms       Smooth tracking response
Tuck response curve             1.00        Adjust sensitivity curve
Tuck maximum                    100%        Limit maximum Y output
Invert tuck                     OFF         Reverse Y-axis output

Adjustable ranges:
- Tuck/upright distances: deadzone + 0.5 cm to 100 cm.
- Deadzone: 0 to 5 cm, constrained below both full distances.
- Smoothing: 0 to 300 ms.
- Response curve: 0.40 to 3.00.
- Maximum output: 10% to 100%.

Reset tuck response restores all default tuck response settings,
including inversion.

8. HOW TO ADJUST THE RESPONSE
-----------------------------
FULL DISTANCE
Smaller distance = more sensitive.
Larger distance = less sensitive.
At the full-distance threshold, the feature reaches its configured
maximum output (100% by default). Left/right and tuck/upright can use
different distances for a natural range of movement.

DEADZONE
A larger deadzone filters unwanted small motions around neutral but
requires more deliberate movement to begin producing input.

SMOOTHING
0 ms gives the quickest response. Higher values smooth tracking jitter
but introduce more gradual changes to the output. Start with the
defaults and increase in small steps if movement is too twitchy.

RESPONSE CURVE
1.00 = linear response.
Below 1.00 = stronger response near the centre.
Above 1.00 = gentler response near the centre and stronger progression
towards full input. This can be useful for precise steering.

MAXIMUM OUTPUT
100% permits the full XInput range. For example, 70% limits the
emulated input to 70% in either direction even when you reach the
configured full-distance threshold. The game's own input settings may
further alter how that feels.

9. HOTKEYS
----------
DEFAULT KEY     ACTION
F6              Toggle motion steering
F7              Calibrate steering centre
F8              Toggle rider tuck
F9              Calibrate tuck neutral

Each can be reassigned independently in the HOTKEYS section:
1. Select the appropriate "Bind ..." button.
2. Press a supported key (A-Z, 0-9 or F1-F12).
3. Escape cancels binding.
4. A key cannot be used for two actions within this plugin.
5. Select "Save all settings" to retain the assignment.

"Reset hotkeys (F6-F9)" restores the four default assignments.

The script detects key transitions to avoid repeatedly toggling a
feature while its key is held. It polls in rendered frames and also
when its UI is drawn. If the default keyboard mode does not detect
your key, try "Direct ImGui keys (alternative keyboard mode)".
If there is a keyboard conflict or the runtime does not deliver
keypresses, the on-screen buttons remain an alternative.

10. XINPUT SLOT
---------------
The shared XInput slot can be selected from 0 to 3; the default is 0.
Both enabled features target the same selected controller slot.
The script alters LX and/or LY in the states requested by the game.

This is not a standalone virtual Xbox controller driver. It relies
on UEVR's XInput integration and the game requesting the selected
XInput slot. Check the per-slot poll counters if your game does not
respond to the emulated axes.

11. TRACKING-LOSS HANDLING AND DIAGNOSTICS
----------------------------------------
V2.0 separates each feature's requested enable state from tracking
availability. An invalid tracking sample pauses only the affected
feature instead of disabling it permanently or clearing calibration.
When valid data returns, an armed and calibrated feature resumes.

During a pause, the real controller axis passes through. The other
feature can continue independently. If your tracking origin or riding
position has changed, recalibrate manually before continuing. Use
the ON/OFF controls if you do not want automatic resumption.

STATUS MESSAGES
OFF (normal stick)
    No axis override; normal stick input is retained.

ARMED - tracking paused (normal stick)
    Enabled preference is retained, but no valid sample is available.

ARMED - calibrate centre
    Tracking is available; neutral calibration is still required.

ON
    Enabled, calibrated and receiving valid tracking data.

LIVE DIAGNOSTICS
- VR runtime readiness, HMD active flag and engine tick count.
- Controller IDs, pose source and invalid-sample counters.
- Grip spacing, controller heights and steering delta.
- Head height and neutral height for tuck.
- Target percentage: the calculated requested motion input.
- Output percentage: the smoothed result (0 when not active).
- Raw output axis value: -32768 to +32767 at full scale.
- XInput per-slot and selected-slot polls; original X/Y values.
- Most recent key, number of detected presses, keyboard polling
  status, render keyboard frames and UI draw count.

The script uses available pose data and checks for unusable samples.
It cannot guarantee that every runtime reports loss of tracking
immediately or distinguish every stale pose from valid tracking.

12. SAVE / LOAD AND IMPORT
--------------------------
"Save all settings" stores the response settings, modes, inversion
preferences, shared XInput slot, keyboard mode and all four hotkeys in:

BikeVRControls.json

"Load all settings" restores that file if it exists.
The combined settings are also loaded automatically at script start.
If the combined file is missing, available legacy settings may be
imported automatically.

"Import previous steering / RiderLean settings" reads the available
prior steering settings (BikeHandlebarSteering.json preferred over
BikeMotionSteering.json) and RiderLean.json. The migration uses
standard controller pose and push/pull steering initially. Save all
settings after importing to create or update the combined settings.

ON/OFF states and neutral calibrations are intentionally NOT saved.
After loading/importing settings or starting a new session, calibrate
and enable the features you want to use.

13. COMPATIBILITY AND LIMITATIONS
---------------------------------
Designed as a game-independent UEVR Nightly plugin for motorbike games
that read steering on XInput LX and rider tuck/lean on XInput LY.

V2.0 has been user-tested successfully on the original setup. Compatibility
with other games, UEVR builds, VR runtimes and hardware is not guaranteed.
Games with different axis bindings or no analogue rider tuck may need
in-game configuration or may not support the feature.

The script does not provide automatic throttle/brake, change game
physics, or directly move the rider animation. It emulates analogue
stick input. No original game files are replaced.

14. QUICK REFERENCE
-------------------
STEERING: F7 calibrate, F6 toggle; push/pull by default.
TUCK:     F9 calibrate, F8 toggle; lower/raise head.
SAVE:     Save all settings after adjusting.
NEXT USE: Recalibrate and enable the desired features.
UPGRADE:  Remove old steering and RiderLean Lua scripts first.

For full setup and troubleshooting instructions, see:
README_01_BikeVRControls_Installation.txt

======================================================================
