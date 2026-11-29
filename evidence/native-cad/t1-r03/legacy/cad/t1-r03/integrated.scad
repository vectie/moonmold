// Integrated R03 machining study. Motor faces and braced links are single parts.
// This removes duplicated bolt-up adapter plates from the rejected 8.29 kg body.
include <body.scad>
include <foot.scad>
include <tool.scad>
include <harness-paths.scad>
mode="integrated";
show_harness=false;
body_part="LINK-2-3";
check_part="LINK-2-3";
lead_override=[];
collision_drive=-1;

// R03 assembly overrides: one current sole/tool design, no old placeholder sole
// or rectangular gripper hidden underneath the new parts.
module foot_plate() {foot_assembly();}
module motor(f) {
 m=motor_data(f);
 color("#293744") difference() {
  translate([0,0,-m[1]]) cylinder(d=m[0],h=m[1]-m[2]);
  if(f=="AK45") translate([0,0,-1.3]) cylinder(d=18,h=1.4);
 }
 color("#a3adb6") difference() {
  if(f=="AK80") translate([0,0,-11.2]) cylinder(d=71,h=11.2);
  if(f=="AK60") translate([0,0,-18.5]) cylinder(d=57,h=18.5);
  if(f=="AKH") translate([0,0,-1]) cylinder(d=64,h=1);
  if(f=="AK80") translate([0,0,-4.2]) cylinder(d=21,h=4.3);
 }
}
module wrist(angles=[0,0]) {
 rotate([90,0,0]) cartridge("AK45",-angles[0]);
 rotate([0,angles[0],0]) {
  color("#dce5e9") wrist_carrier();
  translate([0,-54,-110]) rotate([0,90,0]) rotate([0,0,180]) cartridge("AK45",angles[1]);
  translate([34,-54,-110]) rotate([angles[1],0,0]) {
   color("#dce5e9") tool_carrier();
   translate([31,0,-70]) rotate([180,0,0]) {
    tool_assembly();
    // Purchased hand workspace envelope only; no claimed finger/screw detail.
    if(show_purchased) translate([-75.5,-27,33.5]) color([.22,.32,.37,.35]) cube([151,54,116.3]);
   }
  }
 }
}

function sr(f)=motor_data(f)[0]/2+7;
function rr(f)=f=="AKH"?11:f=="AK45"?4:23;
function rz(f)=f=="AKH"?10:f=="AK45"?7:f=="AK60"?10.5:12;
function sf(i)=let(f=family(i),m=motor_data(f)) pose(i)*T([0,0,8-m[2]]);
function rf(i)=pose(i)*T([0,0,rz(family(i))]);

module bare_stator(f) {
 m=motor_data(f); inner=f=="AK45"?38:f=="AK80"?74:f=="AK60"?59:66;
 difference() {
  union() {
   linear_extrude(4) union() {
    circle(d=m[0]+6);
    for(a=[45:90:315]) rotate(a) hull() {
     translate([m[0]/2,0]) circle(d=12);
     translate([sr(f),0]) circle(d=12);
    }
   }
   for(a=[45:90:315]) rotate(a) translate([sr(f),0,4]) cylinder(d=12,h=3);
  }
  translate([0,0,-1]) cylinder(d=inner,h=10);
  translate([0,0,-1]) linear_extrude(10) bolt_circle(m[3],m[4],m[5],m[6]);
 }
}
module csink(pcd,n,clear,head,top,phase=0) {
 linear_extrude(top+1) bolt_circle(pcd,n,clear,phase);
 for(a=[0:n-1]) rotate(a*360/n+phase)
  translate([pcd/2,0,top-(head-clear)/2]) cylinder(d1=clear,d2=head,h=(head-clear)/2+0.01);
}
module bare_rotor(f) {
 if(f=="AKH") difference() {
  union(){cylinder(d=64,h=6);cylinder(d=35,h=10);}
  csink(50,9,5.5,10.2,6); cylinder(d=8,h=11);
 }
 if(f=="AK60") difference() {
  union(){cylinder(d=60,h=6.5);for(a=[45:90:315]) rotate(a) translate([23,0,6.5]) cylinder(d=10,h=4);}
  csink(30,3,4.5,8.2,6.5,90);
 }
 if(f=="AK80") difference() {
  // Finished pilot Ø21 g6, represented at its 20.980 mm lower limit.
  union(){cylinder(d=56,h=8);translate([0,0,-4.2]) cylinder(d=20.98,h=4.2);
   for(a=[45:90:315]) rotate(a) translate([23,0,8]) cylinder(d=10,h=4);}
  linear_extrude(9) bolt_circle(28,6,4.5,90);
  translate([0,0,4]) linear_extrude(5) bolt_circle(28,6,7.5,90);
 }
 if(f=="AK45") difference() {
  union(){cylinder(d=34,h=4.5);cylinder(d=16,h=7);}
  csink(24,6,3.4,6.2,4.5);
 }
}
module lattice(A,B,ra,rb,d=8,la=0,lb=0) {
 start=[for(i=[0:3]) point(A,[ra*cos(45+i*90),ra*sin(45+i*90),0])];
 end=[for(i=[0:3]) point(B,[rb*cos(45+i*90),rb*sin(45+i*90),0])];
 na=point(A,[0,0,1])-point(A); nb=point(B,[0,0,1])-point(B);
 aa=[for(i=[0:3]) start[i]+na*(len(lead_override)==2?lead_override[0]:la)];
 bb=[for(i=[0:3]) end[i]+nb*(len(lead_override)==2?lead_override[1]:lb)];
 mid=[for(i=[0:3]) (aa[i]+bb[i])/2];
 for(i=[0:3]) {
  rod(start[i],aa[i],d);rod(bb[i],end[i],d);
  rod(aa[i],bb[i],d); rod(mid[i],mid[(i+1)%4],5);
  rod(aa[i],mid[(i+1)%4],5);rod(mid[i],bb[(i+1)%4],5);
  if((len(lead_override)==2?lead_override[0]:la)>=0) rod(start[i],aa[(i+1)%4],5);
  if((len(lead_override)==2?lead_override[1]:lb)>=0) rod(bb[i],end[(i+1)%4],5);
 }
}
module stator_at(i) {
 multmatrix(pose(i)) translate([0,0,-motor_data(family(i))[2]]) bare_stator(family(i));
}
module rotor_at(i) { multmatrix(pose(i)) bare_rotor(family(i)); }
module integrated_link(i,j) {
 rotor_at(i);stator_at(j);
 leads=i==1||i==8?[0,10]:i==15||i==22?[0,-80]:
  i==16||i==23?[0,-80]:i==17||i==24?[10,-70]:[0,0];
 lattice(rf(i),sf(j),rr(family(i)),sr(family(j)),i==2||i==9?10:8,leads[0],leads[1]);
}
module integrated_pelvis() {
 for(i=[0,7,6]) stator_at(i);
 lattice(sf(0),sf(6),sr(family(0)),sr(family(6)),8,10,-90);
 lattice(sf(7),sf(6),sr(family(7)),sr(family(6)),8,10,-90);
}
module integrated_torso() {
 rotor_at(13);stator_at(14);stator_at(21);
 lattice(rf(13),sf(14),rr(family(13)),sr(family(14)),8,0,-90);
 lattice(rf(13),sf(21),rr(family(13)),sr(family(21)),8,0,-90);
 lattice(sf(14),sf(21),sr(family(14)),sr(family(21)),6,-90,-90);
}
module integrated_shank(i) {
 B=T([60,i==3?125:-125,241]); rotor_at(i);pad(B,30);
 lattice(rf(i),B*T([0,0,2.5]),rr(family(i)),15,10);
}
module integrated_distal(i) {
 side=i==18?1:-1;B=T([116.5,320*side-4*side,730])*RX(90*side);
 rotor_at(i);pad(B,30);lattice(rf(i),B*T([0,0,2.5]),rr(family(i)),15,8);
}
module integrated_part(name) {
 for(pair=links) if(name==str("LINK-",pair[0],"-",pair[1])) integrated_link(pair[0],pair[1]);
 if(name=="SHANK-L") integrated_shank(3);
 if(name=="SHANK-R") integrated_shank(10);
 if(name=="DISTAL-L") integrated_distal(18);
 if(name=="DISTAL-R") integrated_distal(25);
 if(name=="PELVIS") integrated_pelvis();
 if(name=="TORSO") integrated_torso();
 if(name=="DECK") generic_deck();
}
module purchased_collision() {
 for(i=drives) if(collision_drive<0||collision_drive==i) multmatrix(pose(i)) {
  f=family(i);m=motor_data(f);
  // Exclude 0.05 mm only at intended mating faces. Coplanar triangles otherwise
  // create zero-thickness intersection meshes; this is not a clearance claim.
  translate([0,0,-m[1]]) cylinder(d=m[0],h=m[1]-m[2]-.05);
  if(f=="AK60") translate([0,0,-18.5]) cylinder(d=57,h=18.45);
  if(f=="AK80") translate([0,0,-11.2]) difference() {
   cylinder(d=71,h=11.15);translate([0,0,6.9]) cylinder(d=21,h=4.4);
  }
 }
}
module integrated_body() {
 if(show_purchased) for(i=drives) multmatrix(stator_fk(i)) motor(family(i));
 color("#acbfc6") integrated_pelvis();
 for(pair=links) color("#acbfc6") multmatrix(rotor_fk(pair[0])*inv(pose(pair[0]))) integrated_link(pair[0],pair[1]);
 color("#acbfc6") multmatrix(rotor_fk(13)*inv(pose(13))) integrated_torso();
 for(i=[3,10]) multmatrix(rotor_fk(i)*inv(pose(i))) {
  color("#acbfc6") integrated_shank(i);
  translate([60,i==3?125:-125,241])
   translate([0,0,-81]) rotate([0,-qbody[i==3?4:11],0]) translate([-78,0,-90])
    rotate([-qbody[i==3?5:12],0,0]) translate([0,0,-70]) ankle([qbody[i==3?4:11],qbody[i==3?5:12]]);
 }
 for(i=[18,25]) multmatrix(rotor_fk(i)*inv(pose(i))) {
  color("#acbfc6") integrated_distal(i);
  translate([60,i==18?320:-320,730]) if(i==18) wrist([qbody[19],qbody[20]]);
   else mirror([0,1,0]) wrist([-qbody[26],-qbody[27]]);
 }
}
if(mode=="integrated") {
 integrated_body();
 if(show_harness) harness_overlay();
}
if(mode=="integrated-part") integrated_part(body_part);
if(mode=="integrated-collision") intersection(){ integrated_part(check_part);purchased_collision(); }
