# Design brief: floor-mounted guard case for RPLIDAR S2 + Raspberry Pi 4

## Use
An interactive floor-projection game, mainly for kids. The lidar sits on the floor just
outside the play area and detects movement. The case must protect the lidar and Pi from
kicks, stepping and yanked cables.

## Hardware
- RPLIDAR S2: 77 x 77 x 38.85 mm, 190 g. Mounts from below with 4x M3 screws, which must
  enter the unit by no more than 4 mm. Take the hole spacing, scan-plane height and
  connector position from the attached datasheet drawing.
- Raspberry Pi 4B: 85 x 56 mm board, M2.5 holes on a 58 x 49 mm pattern, 3.5 mm from the
  edges at the end away from the USB/Ethernet ports.
- PoE HAT on the Pi (model not yet confirmed): allow 30 mm above the board, with airflow.
- Slamtec USB serial adapter between the lidar and a Pi USB port. Size not yet measured:
  reserve a 55 x 30 x 15 mm bay, and room for the USB plug and lidar cable bend.
- External cables: Ethernet and micro-HDMI only. They leave the Pi on different sides,
  so leave room for both plugs and their bends.

## Requirements
- Lidar view: front 180 degrees completely clear at the scan plane, with margin above and
  below for the S2's 1.5 degree scan tilt. The rear 180 degrees may be solid.
- Pi compartment behind the lidar, not under it, to keep the case low.
- Kick and step protection: a roof over the lidar carried by the rear wall and, if needed,
  side supports outside the front 180 degrees. The roof must not touch the spinning head
  and must take a child's weight (design for 40 kg) without loading the lidar.
- No sharp edges or finger traps. Chamfer or round everything a child can touch, and
  slope the outer faces so feet slide off. Keep fingers away from the rotating head where
  this does not block the scan.
- Both cables exit at the rear, away from the play area, with internal strain relief
  (clamp or zip-tie anchors) so a pull does not load the ports.
- Ventilation for the Pi and PoE HAT, plus a gap for the lidar's heat.
- Flat base with shallow recesses for removable tape or velcro.
- Lid removable with screws (not snap-fit), giving access to the SD card.

## Printing
- Bambu Lab A1, 256 x 256 x 256 mm. Split into parts that print without support where
  possible. PETG suggested for impact toughness.
- Deliver STL or 3MF for each part, plus STEP.
- Make wall thickness, clearances, HAT height, adapter bay size and scan-plane height
  editable parameters.

## Before finishing
Show a cross-section and exploded view, run a stress test on the roof and its supports,
and list every dimension you assumed so it can be measured.
