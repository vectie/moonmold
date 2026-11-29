// Vectie T1 r02 editable full-body integration assembly.
// Detailed wrist/ankle parts are in joints.scad; other body links are integration
// envelopes, not released load-bearing fabrication parts. No image textures.
include <joints.scad>
mode="integration";
// Canonical MoonLink 28 body coordinates, degrees. Grippers are separate.
qbody=[0,0,0,0,0,0,0, 0,0,0,0,0,0,0,
       -15,10,0,-45,0,0,0, -15,-10,0,-45,0,0,0];
left_opening=70;
right_opening=70;

module axis_frame(f,axis,a) {
 if(axis=="x") rotate([0,90,0]) motor(f);
 if(axis=="y") rotate([-90,0,0]) motor(f);
 if(axis=="z") motor(f);
 rotate(a=a,v=axis=="x"?[1,0,0]:axis=="y"?[0,1,0]:[0,0,1]) children();
}

module rectangular_tube(length,w=40,t=2) {
 color("#a7bec8") translate([-w/2,-w/2,-length]) difference() {
  cube([w,w,length]); translate([t,t,-1]) cube([w-2*t,w-2*t,length+2]);
 }
}

module flange(w=60) {
 color("#d9a46b") linear_extrude(6) difference() {
  square([w,w],center=true); interface_holes();
 }
}

module ankle_from_shank(a) {
 // Exact inverse of the detailed foot-up roll/pitch/shank interface chain.
 translate([0,0,-81]) rotate([0,-a[0],0]) translate([-78,0,-90])
  rotate([-a[1],0,0]) translate([0,0,-70]) ankle(a);
}

module leg(a,side=1) {
 translate([0,side*125,840]) axis_frame("AK60","z",a[0]) {
  rectangular_tube(60,55);
  translate([0,0,-60]) axis_frame("AK80","x",a[1]) {
   rectangular_tube(60,55);
   translate([0,0,-60]) axis_frame("AKH","y",a[2]) {
    flange(); rectangular_tube(270);
    translate([0,0,-270]) axis_frame("AKH","y",a[3]) {
     flange(); rectangular_tube(209);
     translate([0,0,-209]) ankle_from_shank([a[4],a[5]]);
    }
   }
  }
 }
}

module arm(a,side=1) {
 translate([0,side*235,1280]) axis_frame("AK80","y",a[0]) {
  translate([0,side*85,0]) axis_frame("AK80","x",a[1]) {
   rectangular_tube(60,40);
   translate([0,0,-60]) axis_frame("AK60","z",a[2]) {
    rectangular_tube(245,30,1.5);
    translate([0,0,-245]) axis_frame("AK60","y",a[3]) {
     rectangular_tube(125,30,1.5);
     translate([0,0,-125]) axis_frame("AK45","z",a[4]) {
      rectangular_tube(90,30,1.5);
      translate([0,0,-90]) if(side==1) wrist([a[5],a[6]]);
       else mirror([0,1,0]) wrist([-a[5],-a[6]]);
     }
    }
   }
  }
 }
}

module torso() {
 color("#233d50") translate([-85,-190,965]) difference() {
  cube([170,380,360]); translate([3,3,3]) cube([164,374,354]);
  for(z=[45,90,135,180,225,270]) translate([-1,25,z]) cube([6,330,12]);
 }
 // Stock battery/cradle envelope: long axis vertical, source dimensions 365x95x100.
 color("#3e4b53") translate([-190,-47.5,970]) cube([100,95,365]);
 color("#3b596a") translate([72,-90,1020]) cube([40,180,260]); // electronics bay
 color("#c8d6dd") translate([-45,-65,1340]) cube([90,130,70]); // fixed head
 color("#1e2e3b") translate([46,-50,1360]) cube([20,100,25]);
 color("#77b8c4") translate([67,-34,1372]) rotate([0,90,0]) cylinder(d=15,h=2);
}

color("#526d7b") translate([-65,-155,800]) cube([130,310,50]);
leg([for(i=[0:5]) qbody[i]],1);
leg([for(i=[7:12]) qbody[i]],-1);
translate([0,0,890]) axis_frame("AK80","z",qbody[6])
 {
  color("#a7bec8") translate([-20,-20,0]) difference() {
   cube([40,40,70]); translate([3,3,-1]) cube([34,34,72]);
  }
  translate([0,0,70]) axis_frame("AK80","x",qbody[13]) {
   color("#a7bec8") translate([0,-70,-20]) cube([8,140,45]);
   translate([0,0,-960]) {
    torso();
    arm([for(i=[14:20]) qbody[i]],1);
    arm([for(i=[21:27]) qbody[i]],-1);
   }
  }
 }
