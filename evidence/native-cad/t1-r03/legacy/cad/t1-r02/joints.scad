// Vectie T1 r02. Original parametric geometry, dimensions in mm.
// Supplier products are dimensioned envelopes; no supplier CAD is redistributed.
// The machined parts are geometry, not bitmap textures. See engineering/r02.
$fn = 80;
mode = "assembly";
part = "W-STATOR";
q = [0,0];
exploded = 0;
pair = 0;

// Motor records: diameter, length, static-face setback from output face,
// static PCD/count/hole/phase, output PCD/count/hole, output pilot diameter/depth.
// PCDs from dimensioned supplier drawings. Positive Z points out of the shaft.
function motor_data(f) =
 f=="AK45" ? [55,56.5,0,48,6,3.4,0,24,6,3.4,18,1.3] :
 f=="AK80" ? [98,61.9,11.2,89,8,3.4,0,28,6,4.5,21,4.2] :
 f=="AK60" ? [79,67,18.5,68,8,3.4,0,30,3,4.5,57,18.3] :
 [90,81.5,1,81,12,3.4,0,50,9,5.5,64,0.8];

module bolt_circle(pcd,n,d,phase=0) {
 for(a=[0:n-1]) rotate(a*360/n+phase) translate([pcd/2,0]) circle(d=d);
}

module interface_holes(p=30,d=5.5) {
 for(x=[-1,1],y=[-1,1]) translate([x*p/2,y*p/2]) circle(d=d);
}

module lug_profile(r,extension=44,width=44) {
 union() {
  circle(r=r);
  translate([r-5,-width/2]) square([extension+5,width]);
 }
}

module static_profile(f) {
 m=motor_data(f); r=m[0]/2+7;
 inner=f=="AK45" ? 38 : f=="AK80" ? 74 : f=="AK60" ? 59 : 66;
 difference() {
  union() {
   lug_profile(r);
   for(a=[135,225]) rotate(a) translate([r+4,0]) circle(d=14);
  }
  circle(d=inner);
  bolt_circle(m[3],m[4],m[5],m[6]);
  translate([r+22,0]) interface_holes();
  for(a=[135,225]) rotate(a) translate([r+4,0]) circle(d=5.5);
 }
}

module support_profile(f) {
 small=f=="AK45"; m=motor_data(f); r=m[0]/2+7;
 bearing_od=small ? 28 : 42;
 difference() {
  union() {
   circle(d=small?50:bearing_od+20);
   for(a=[135,225]) rotate(a) hull() {
    circle(d=18);
    translate([r+4,0]) circle(d=14);
   }
  }
  circle(d=bearing_od);
  bolt_circle(small?42:bearing_od+10,4,3.4,0);
  for(a=[135,225]) rotate(a) translate([r+4,0]) circle(d=5.5);
 }
}

module bearing_pod(f) {
 small=f=="AK45"; od=small?28:42; id=small?12:20; w=small?8:12;
 difference() {
  cylinder(d=small?50:od+20,h=w+2);
  translate([0,0,2]) cylinder(d=od,h=w+1); // finish bore H7 after anodizing
  // Retain only the outer-ring face. Do not bear against the seal or inner ring.
  translate([0,0,-1]) cylinder(d=od-3,h=w+6);
  linear_extrude(w+5) bolt_circle(small?42:od+10,4,3.4,0);
 }
}

module bearing_cap(f) {
 small=f=="AK45"; od=small?28:42; id=small?12:20;
 difference() {
  linear_extrude(2) difference() {
   circle(d=small?50:od+20); circle(d=od-3);
   bolt_circle(small?42:od+10,4,3.4,0);
  }
  // Wrist: DIN 7984 M3 low heads, 2 high, recessed 1; no head washer.
  if(small) translate([0,0,1]) linear_extrude(2) bolt_circle(42,4,6,0);
 }
}

module rotor_hub(f) {
 small=f=="AK45"; m=motor_data(f); shaft=small?12:20;
 flange=small?34:50; length=small?34:52;
 difference() {
  union() {
   translate([0,0,-m[11]]) cylinder(d=m[10],h=m[11]); // finish male pilot g6
   cylinder(d=flange,h=6);
   cylinder(d=shaft,h=length);
   translate([0,0,small?12:22]) cylinder(d=shaft+4,h=2);
  }
  translate([0,0,-0.1]) linear_extrude(6.2) bolt_circle(m[7],m[8],m[9]);
  translate([0,0,length-12]) cylinder(d=3.3,h=13); // M4x0.7, 10 deep
  translate([shaft/2-1,-shaft,small?26:42]) cube([shaft,shaft*2,12]);
 }
}

module output_cap(f) {
 small=f=="AK45"; shaft=small?12:20; od=small?60:64; h=small?8:10;
 difference() {
  linear_extrude(h) union() {
   offset(r=3) offset(delta=-3) square([44,44],center=true);
   translate([-24,0]) circle(d=12);
  }
  translate([0,0,-1]) linear_extrude(h+2) difference() {
   circle(d=shaft);
   translate([shaft/2-1,-shaft]) square([shaft,shaft*2]);
  }
  linear_extrude(h+1) interface_holes(p=30,d=5.5);
  translate([-od/2-1,-0.5,-1]) cube([od/2+1,1,h+2]);
  translate([-24,0,h/2]) rotate([90,0,0]) cylinder(d=small?4.5:5.5,h=od+2,center=true);
 }
}

module motor(f) {
 m=motor_data(f);
 color("#293744") translate([0,0,-m[1]]) cylinder(d=m[0],h=m[1]-m[2]);
 color("#b5bec6") translate([0,0,-m[2]]) cylinder(d=m[10]+8,h=m[2]+1);
 color("#46696b") translate([m[0]/2-5,-6,-m[1]+10]) cube([10,12,8]);
}

module cartridge_static(f) {
 small=f=="AK45"; m=motor_data(f); r=m[0]/2+7;
 z=small?8:18; w=small?8:12; shaft=small?12:20;
 motor(f);
 // Plate sits OUTSIDE the stator mounting face, toward positive local Z.
 color("#c6d6df") translate([0,0,-m[2]-exploded]) linear_extrude(4) static_profile(f);
 for(a=[135,225]) rotate([0,0,a]) translate([r+4,0,4-m[2]])
  color("#8299a3") cylinder(d=10,h=z+m[2]-4);
 color("#c6d6df") translate([0,0,z+exploded]) linear_extrude(4) support_profile(f);
 color("#a9b8c1") translate([0,0,z+4+exploded]) bearing_pod(f);
 color("#48535c") translate([0,0,z+6+exploded]) difference() {
  cylinder(d=small?28:42,h=w); cylinder(d=shaft,h=w+1);
 }
 color("#c6d6df") translate([0,0,z+w+6+exploded]) bearing_cap(f);
}

module cartridge(f,angle=0) {
 small=f=="AK45"; shaft=small?12:20;
 cartridge_static(f);
 color("#d99b63") rotate([0,0,angle]) rotor_hub(f);
 color("#9caab2") translate([0,0,small?22:36]) difference() {
  cylinder(d=shaft+4,h=small?4:6); cylinder(d=shaft+0.2,h=7);
 }
 color("#d99b63") translate([0,0,small?26:42]) rotate([0,0,angle]) output_cap(f);
 color("#929a9f") translate([0,0,small?34:52]) linear_extrude(2)
  difference() { circle(d=24); circle(d=4.5); }
}

// Collision pairs exclude intended bearing/shaft/motor mates. These test selected
// non-mating solid groups, not cables, screws, a whole body, or continuous motion.
module wrist_downstream(angles) {
 rotate([0,angles[0],0]) {
  wrist_carrier();
  translate([0,-54,-110]) rotate([0,90,0]) rotate([0,0,180]) cartridge("AK45",angles[1]);
  translate([34,-54,-110]) rotate([angles[1],0,0]) {
   tool_carrier(); translate([6,-25,-135]) cube([50,50,65]);
  }
 }
}

module ankle_downstream(angles) {
 rotate([angles[1],0,0]) {
  ankle_carrier();
  translate([78,0,90]) {
   rotate([-90,0,0]) rotate([0,0,90]) cartridge("AK80",angles[0]);
   rotate([0,angles[0],0]) shank_carrier();
  }
 }
}

module collision_pair(which,angles) {
 if(which==0) intersection() {
  rotate([90,0,0]) cartridge_static("AK45"); wrist_downstream(angles);
 }
 if(which==1) intersection() {
  rotate([0,90,0]) rotate([0,0,180]) cartridge_static("AK45");
  translate([34,0,0]) rotate([angles[1],0,0]) tool_carrier();
 }
 if(which==2) intersection() {
  union() {
   rotate([0,90,0]) rotate([0,0,-90]) cartridge_static("AK80");
   translate([0,0,-70]) { foot_plate(); ankle_base(); }
  }
  ankle_downstream(angles);
 }
 if(which==3) intersection() {
  union() {
   rotate([-90,0,0]) rotate([0,0,90]) cartridge_static("AK80");
   translate([-78,0,-90]) ankle_carrier();
  }
  rotate([0,angles[0],0]) shank_carrier();
 }
}

module wrist(angles=[0,0]) {
 // Pitch Y then yaw X. Carrier distances are real motor-clearance inputs.
 rotate([90,0,0]) cartridge("AK45",-angles[0]);
 rotate([0,angles[0],0]) {
  color("#dce5e9") wrist_carrier();
  translate([0,-54,-110]) rotate([0,90,0]) rotate([0,0,180]) cartridge("AK45",angles[1]);
  translate([34,-54,-110]) rotate([angles[1],0,0]) {
   color("#dce5e9") tool_carrier();
   color("#374f5b") translate([6,-25,-135]) cube([50,50,65]);
  }
 }
}

module holes_y(center,spacing=30,d=5.5,depth=20) {
 translate(center) rotate([90,0,0]) linear_extrude(depth,center=true) {
  interface_holes(spacing,d); circle(d=26);
 }
}
module holes_x(center,spacing=30,d=5.5,depth=20) {
 translate(center) rotate([0,90,0]) linear_extrude(depth,center=true) {
  interface_holes(spacing,d); circle(d=26);
 }
}

module wrist_carrier() {
 // One-piece 7075-T6 L carrier. Input: pitch output end plane Y=-34.
 // Output: yaw static lug face X=4, centered Y=-54,Z=-53.5.
 difference() {
  union() {
   translate([-25,-40,-25]) cube([50,6,50]);
   translate([4,-76,-75.5]) cube([6,42,100.5]);
  }
  holes_y([0,-37,0]);
  holes_x([7,-54,-53.5]);
 }
}

module tool_carrier() {
 // Universal 30 mm square M5 tool datum; gripper-specific adapter is separate.
 difference() {
  union() {
   translate([0,-25,-25]) cube([6,50,50]);
   translate([0,-25,-70]) cube([6,50,70]);
   translate([0,-25,-70]) cube([56,50,6]);
  }
  holes_x([3,0,0]);
  translate([31,0,-71]) linear_extrude(9) interface_holes();
 }
}

module foot_plate() {
 linear_extrude(4) difference() {
  offset(r=10) offset(delta=-10) translate([-78,-75]) square([280,150]);
  for(x=[-38,162],y=[-50,50]) translate([x,y]) circle(d=6.5);
  for(x=[-15,20],y=[-50,-25]) translate([x,y]) circle(d=5.5);
  translate([42,0]) interface_holes();
 }
}

module ankle(angles=[0,0]) {
 color("#c6d6df") foot_plate();
 color("#c6d6df") ankle_base();
 translate([0,0,70]) {
  rotate([0,90,0]) rotate([0,0,-90]) cartridge("AK80",angles[1]); // roll X
  rotate([angles[1],0,0]) {
   color("#dce5e9") ankle_carrier();
   translate([78,0,90]) {
    rotate([-90,0,0]) rotate([0,0,90]) cartridge("AK80",angles[0]); // pitch Y
    rotate([0,angles[0],0]) {
     color("#dce5e9") shank_carrier();
     color("#889fa9") translate([-15,-15,81])
      difference() { cube([30,30,180]); translate([2,2,-1]) cube([26,26,182]); }
    }
   }
  }
 }
}

module ankle_carrier() {
 // Roll output end X=52; pitch static lug outer face datum (78,-7.2,12).
 // X=42 placed this plate through the fixed roll bearing pod.
 difference() {
  union() {
   translate([52,-25,-25]) cube([6,50,50]);
   translate([53,-7.2,-13]) cube([50,6,50]);
  }
  holes_x([55,0,0]);
  holes_y([78,-4.2,12]);
 }
}

module ankle_base() {
 difference() {
  union() {
   translate([-7.2,-103,4]) cube([6,50,91]);
   translate([-25,-103,4]) cube([55,83,6]);
  }
  holes_x([-4.2,-78,70]);
  for(x=[-15,20],y=[-50,-25]) translate([x,y,3]) cylinder(d=5.5,h=9);
 }
}

module shank_carrier() {
 // Pitch output end plane Y=52; returns the shank toward Y=0 above the motor.
 difference() {
  union() {
   translate([-25,52,-25]) cube([50,6,106]);
   translate([-25,-25,75]) cube([50,83,6]);
  }
  holes_y([0,55,0]);
  translate([0,0,74]) linear_extrude(9) interface_holes();
 }
}

module selected_part(name) {
 if(name=="W-STATOR") linear_extrude(4) static_profile("AK45");
 if(name=="W-SUPPORT") linear_extrude(4) support_profile("AK45");
 if(name=="W-POD") bearing_pod("AK45");
 if(name=="W-CAP") bearing_cap("AK45");
 if(name=="W-HUB") rotor_hub("AK45");
 if(name=="W-OUTPUT") output_cap("AK45");
 if(name=="A-STATOR") linear_extrude(4) static_profile("AK80");
 if(name=="A-SUPPORT") linear_extrude(4) support_profile("AK80");
 if(name=="A-POD") bearing_pod("AK80");
 if(name=="A-CAP") bearing_cap("AK80");
 if(name=="A-HUB") rotor_hub("AK80");
 if(name=="A-OUTPUT") output_cap("AK80");
 if(name=="FOOT") foot_plate();
 if(name=="W-CARRIER") wrist_carrier();
 if(name=="W-TOOL") tool_carrier();
 if(name=="A-CARRIER") ankle_carrier();
 if(name=="A-BASE") ankle_base();
 if(name=="A-SHANK") shank_carrier();
 if(name=="AXIAL-WASHER") linear_extrude(2) difference() {circle(d=24);circle(d=4.5);}
 if(name=="W-SPACER") linear_extrude(4) difference() {circle(d=16);circle(d=12.2);}
 if(name=="A-SPACER") linear_extrude(6) difference() {circle(d=24);circle(d=20.2);}
 if(name=="W-POST" || name=="A-POST") difference() {
  h=name=="W-POST"?4:25.2;
  cylinder(d=10,h=h);
  if(name=="W-POST") translate([0,0,-1]) cylinder(d=5.5,h=h+2);
  if(name=="A-POST") {
   translate([0,0,-1]) cylinder(d=4.2,h=10); // M5x0.8, 8 deep each end
   translate([0,0,h-9]) cylinder(d=4.2,h=10);
  }
 }
}

if(mode=="wrist") wrist(q);
if(mode=="ankle") ankle(q);
if(mode=="part") selected_part(part);
if(mode=="flat") projection(cut=false) selected_part(part);
if(mode=="collision") collision_pair(pair,q);
