======================================================================
                     BIKE VR CONTROLS V2.0
                    FEATURES & CONTROLS GUIDE
======================================================================

OVERVIEW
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
