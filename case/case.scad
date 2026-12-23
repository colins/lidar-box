// Floor guard case: RPLIDAR S2 + Raspberry Pi 4 + PoE HAT.  Units: mm.
// +Y faces the play area. Lidar axis is at x=0, y=0. Floor is z=0.
part = "assembly"; // tub | lid | assembly | exploded | section | chk_scan | chk_fit

/* [Lidar: datasheet fig. 4-1] */
lidar_w = 77;  lidar_h = 39.8;  lidar_base_h = 20.8;
lidar_holes = 41.7;     // M3 square pattern, max 4 mm into the unit
scan_above_base = 30;   // ESTIMATE: not dimensioned on the drawing

/* [Pi: MEASURE your HAT] */
hat_h = 30;             // space above the Pi board
pi_x = 6;  pi_y = -94.5;  standoff = 5;
/* [USB adapter bay: MEASURE] */
adapter = [24, 55, 15];  adapter_x = 48;  adapter_y = -94;

/* [Case] */
floor_t = 3;  plate_t = 8;  wall_top_z = 54;  lid_t = 8;
top_w = 140;  bot_w = 152;  inner_w = 133;
front_y = 55;  rear_top = -190;  rear_bot = -196;
fin_y = -5;             // nothing tall in front of this line: keeps 180 deg clear
eth_slot = 8;  hdmi_slot = 9;  eth_x = pi_x + 17.75;  hdmi_x = -40;
screws = [for (s=[-1,1], y=[-10,-60,-180]) [s*62, y]];
$fn = 48;

// rounded outline, separate radius at front and rear
module outline(w, y0, y1, rf, rr) hull() for (s=[-1,1]) {
  translate([s*(w/2-rf), y1-rf]) circle(rf);
  translate([s*(w/2-rr), y0+rr]) circle(rr);
}
module slab(z, h=0.01) translate([0,0,z]) linear_extrude(h) children();
module box(x0,x1,y0,y1,z0,z1) translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);

module tub() difference() {
  union() {
    difference() {
      union() {
        hull() {                                    // sloped rear body + fins
          slab(0) outline(bot_w, rear_bot, fin_y, 3, 16);
          slab(wall_top_z-0.01) outline(top_w, rear_top, fin_y, 3, 14);
        }
        hull() {                                    // low lidar plate
          slab(0) outline(bot_w, -60, front_y, 16, 3);
          slab(plate_t-3) outline(bot_w-0.7, -60, front_y, 16, 3);
          slab(plate_t-0.01) outline(bot_w-6.7, -60, front_y-3, 13, 3);
        }
      }
      // electronics cavity
      translate([0,0,floor_t]) linear_extrude(80) outline(inner_w, -186.5, -47.5, 3, 10);
      // lidar bay, open to the front
      box(-inner_w/2, inner_w/2, -44.5, 80, plate_t, 80);
    }
    for (p=screws) translate([p[0],p[1],floor_t]) cylinder(d=9, h=wall_top_z-floor_t);
    for (x=[-24.5,24.5], y=[39,-19])                // Pi standoffs
      translate([pi_x+x, pi_y+y, floor_t]) cylinder(d=6, h=standoff);
    for (s=[-1,1])                                  // adapter rails
      box(adapter_x+s*(adapter[0]/2+1)-0.8, adapter_x+s*(adapter[0]/2+1)+0.8,
          adapter_y-adapter[1]/2, adapter_y+adapter[1]/2, floor_t, floor_t+6);
    for (x=[eth_x, hdmi_x]) box(x-9, x+9, -181, -173, floor_t, 13); // zip-tie bridges
  }
  for (x=[eth_x, hdmi_x]) box(x-5, x+5, -182, -172, floor_t+2, floor_t+6); // tie tunnel
  // cable slots, open at the top so plugs need no threading
  box(eth_x-eth_slot/2, eth_x+eth_slot/2, -200, -184, 13, 80);
  box(hdmi_x-hdmi_slot/2, hdmi_x+hdmi_slot/2, -200, -184, 13, 80);
  box(-7, 7, -49, -43, 12, 80);                     // lidar lead through divider
  for (p=screws) translate([p[0],p[1],wall_top_z-13]) cylinder(d=2.6, h=20);
  for (x=[-24.5,24.5], y=[39,-19])
    translate([pi_x+x, pi_y+y, 1]) cylinder(d=2.1, h=20);
  for (s=[-1,1]) translate([s*lidar_holes/2, 0, 0]) for (y=[-1,1])
    translate([0, y*lidar_holes/2, -0.1]) {
      cylinder(d=3.4, h=20);  cylinder(d=6.5, h=4.6);   // 3.5 web: use M3x6
    }
  for (y=[-140:7:-70]) box(-90, 90, y, y+2.5, 18, 44);  // side vents
  for (s=[-1,1], y=[[-160,-110],[8,48]])                // tape recesses
    box(s*55-12, s*55+12, y[0], y[1], -0.1, 0.8);
}

module lid() difference() {
  union() {
    translate([0,0,wall_top_z]) linear_extrude(lid_t-3) outline(top_w, rear_top, front_y, 16, 14);
    for (i=[0:5]) translate([0,0,wall_top_z+lid_t-3+i*0.5]) linear_extrude(0.5)   // stepped chamfer
      offset(delta=-(i+1)*0.5) outline(top_w, rear_top, front_y, 16, 14);
  }
  for (p=screws) translate([p[0],p[1],0]) {
    translate([0,0,wall_top_z-1]) cylinder(d=3.4, h=30);
    translate([0,0,wall_top_z+lid_t-4]) cylinder(d=6.5, h=10);
  }
}

module lidar() color("#333") translate([0,0,plate_t]) {
  linear_extrude(lidar_base_h) offset(r=14) square(lidar_w-28, center=true);
  translate([0,0,lidar_base_h]) cylinder(d=69, h=lidar_h-lidar_base_h);
}
module pi() { z = floor_t+standoff;
  color("green") box(pi_x-28, pi_x+28, pi_y-42.5, pi_y+42.5, z, z+1.5);
  color("#999") box(pi_x-28, pi_x+28, pi_y-42.5, pi_y+42.5, z+1.6, z+1.5+hat_h);
}
module usb() color("orange") box(adapter_x-adapter[0]/2, adapter_x+adapter[0]/2,
  adapter_y-adapter[1]/2, adapter_y+adapter[1]/2, floor_t, floor_t+adapter[2]);
module all(gap=0) {
  color("#4a90d9") tub();
  translate([0,0,gap*2]) color("#f5a623") lid();
  translate([0,0,gap]) { lidar(); pi(); usb(); }
}

if (part=="m_lidar") lidar();
else if (part=="m_pi") pi();
else if (part=="m_usb") usb();
else if (part=="tub") tub();
else if (part=="lid") translate([0,0,wall_top_z+lid_t]) rotate([180,0,0]) lid(); // top face down
else if (part=="assembly") all();
else if (part=="exploded") all(60);
else if (part=="section") difference() { all(); box(0,100,-250,100,-10,200); }
else if (part=="chk_scan") intersection() {       // must be EMPTY
  union() { tub(); lid(); }
  box(-200, 200, -3, 200, plate_t+scan_above_base-5, plate_t+scan_above_base+5);
}
else if (part=="chk_fit") intersection() {        // must be EMPTY
  union() { tub(); lid(); }
  translate([0,0,0.02]) union() { lidar(); pi(); usb(); }
}
