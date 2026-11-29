// Vectie T1 R03 original body load-path CAD. Millimetres, 7075-T6 unless noted.
// Supplier motors remain dimensional envelopes. Native parts are selectable.
// Engineering construction review: see engineering/r03; no hardware control.
include <../t1-r02/joints.scad>
mode="body";
body_part="LINK-2-3";
qbody=[for(i=[0:27]) 0];
show_purchased=true;
$fn=64;

function T(p)=[[1,0,0,p[0]],[0,1,0,p[1]],[0,0,1,p[2]],[0,0,0,1]];
function RX(a)=[[1,0,0,0],[0,cos(a),-sin(a),0],[0,sin(a),cos(a),0],[0,0,0,1]];
function RY(a)=[[cos(a),0,sin(a),0],[0,1,0,0],[-sin(a),0,cos(a),0],[0,0,0,1]];
function RZ(a)=[[cos(a),-sin(a),0,0],[sin(a),cos(a),0,0],[0,0,1,0],[0,0,0,1]];
MIR=[[1,0,0,0],[0,-1,0,0],[0,0,1,0],[0,0,0,1]];
function inv(F)=let(r=[for(i=[0:2]) [for(j=[0:2]) F[j][i]]],p=[F[0][3],F[1][3],F[2][3]])
 [concat(r[0],[-r[0]*p]),concat(r[1],[-r[1]*p]),concat(r[2],[-r[2]*p]),[0,0,0,1]];
function point(F,p=[0,0,0])=let(v=F*concat(p,[1])) [v[0],v[1],v[2]];
function pose(i)=
 i==0?T([0,125,840])*RX(180):
 i==1?T([-60,125,800])*RY(90):
 i==2?T([60,125,720])*RX(-90):
 i==3?T([60,125,450])*RX(-90):
 i==6?T([0,0,890]):
 i==13?T([-60,0,960])*RY(90):
 i==14?T([0,235,1280])*RX(-90):
 i==15?T([-60,320,1280])*RY(90):
 i==16?T([60,320,1190])*RX(180):
 i==17?T([60,320,945])*RX(-90):
 i==18?T([60,320,820])*RX(180):
 i>=7&&i<=10?MIR*pose(i-7)*MIR:
 i>=21&&i<=25?MIR*pose(i-7)*MIR:T([0,0,0]);
function parent(i)=i==1?0:i==2?1:i==3?2:i==13?6:i==14?13:
 i>=15&&i<=18?i-1:i>=8&&i<=10?i-1:i==21?13:i>=22&&i<=25?i-1:-1;
function family(i)=i==2||i==3||i==9||i==10?"AKH":
 i==0||i==7||i==16||i==17||i==23||i==24?"AK60":
 i==18||i==25?"AK45":"AK80";
function stator_angle(i)=i==1||i==13||i==16?90:i==15?180:
 i==8||i==23?-90:i==22?-180:0;
function rotor_z(f)=f=="AKH"?16:f=="AK45"?14: f=="AK60"?6.5:8;
function output_pitch(f)=f=="AKH"?48:f=="AK45"?30:36;
function stator_frame(i)=let(f=family(i),m=motor_data(f))
 pose(i)*RZ(stator_angle(i))*T([m[0]/2+29,0,4-m[2]]);
function output_frame(i)=pose(i)*T([0,0,rotor_z(family(i))]);
function stator_fk(i)=parent(i)<0?pose(i):rotor_fk(parent(i))*inv(pose(parent(i)))*pose(i);
function rotor_fk(i)=stator_fk(i)*RZ(qbody[i]);
drives=[0,1,2,3,6,7,8,9,10,13,14,15,16,17,18,21,22,23,24,25];
links=[[0,1],[1,2],[2,3],[7,8],[8,9],[9,10],[6,13],
       [14,15],[15,16],[16,17],[17,18],[21,22],[22,23],[23,24],[24,25]];

module pad(F,p=30,t=5) {
 multmatrix(F) linear_extrude(t) difference() {
  offset(r=4) offset(delta=-4) square([p+16,p+16],center=true);
  interface_holes(p); circle(d=26);
 }
}
module rod(a,b,d=8) {
 v=b-a; h=norm(v);
 if(h>0.00001) translate(a) rotate(a=acos(v[2]/h),v=abs(v[2]/h)>0.999999?[1,0,0]:[-v[1],v[0],0])
  cylinder(d=d,h=h);
}
module truss(A,B,pa=30,pb=30,d=8) {
 // Open, one-piece CNC lattice: four chords and eight face diagonals.
 // Diagonals brace the chords and carry torsion; no welded 7075 joints.
 pad(A,pa); pad(B,pb);
 start=[for(i=[0:3]) point(A,[(pa/2)*cos(i*90),(pa/2)*sin(i*90),2.5])];
 end=[for(i=[0:3]) point(B,[(pb/2)*cos(i*90),(pb/2)*sin(i*90),2.5])];
 mid=[for(i=[0:3]) (start[i]+end[i])/2];
 for(i=[0:3]) {
  rod(start[i],end[i],d);
  rod(mid[i],mid[(i+1)%4],5);
  rod(start[i],mid[(i+1)%4],5);
  rod(mid[i],end[(i+1)%4],5);
 }
}
module body_stator(f) {linear_extrude(4) static_profile(f);}
module body_rotor(f) {
 m=motor_data(f);
 if(f=="AK80") difference() {
  union(){cylinder(d=68,h=8);translate([0,0,-4.2]) cylinder(d=21,h=4.2);}
  linear_extrude(9) {bolt_circle(28,6,4.5);interface_holes(36);}
  translate([0,0,4]) linear_extrude(5) bolt_circle(28,6,7.5);
 }
 if(f=="AK60") difference() {
  cylinder(d=76,h=6.5);
  linear_extrude(8) {bolt_circle(30,3,4.5,90);interface_holes(36);}
  // 3 x M4 countersunk screws; 6.5 mm face gives 3.5 mm engagement with M4x10.
  for(a=[90:120:330]) rotate(a) translate([15,0,2.5]) cylinder(d1=4.5,d2=8.5,h=4);
 }
 if(f=="AKH") difference() {
  union(){cylinder(d=64,h=6);cylinder(d=35,h=10);translate([0,0,10]) cylinder(d=82,h=6);}
  linear_extrude(7) bolt_circle(50,9,5.5);
  for(a=[0:40:320]) rotate(a) translate([25,0,3.5]) cylinder(d1=5.5,d2=10.5,h=2.5);
  translate([0,0,9]) linear_extrude(8) bolt_circle(50,9,11);
  linear_extrude(18) interface_holes(48);
  cylinder(d=8,h=17);
 }
 if(f=="AK45") difference() {
  union(){cylinder(d=34,h=4.5);cylinder(d=12,h=9);translate([0,0,9]) cylinder(d=56,h=5);}
  linear_extrude(5) bolt_circle(24,6,3.4);
  for(a=[0:60:300]) rotate(a) translate([12,0,2]) cylinder(d1=3.4,d2=6.5,h=2.5);
  translate([0,0,8]) linear_extrude(7) bolt_circle(24,6,7);
  linear_extrude(16) interface_holes(30);
 }
}
module link_part(i,j) {
 truss(output_frame(i),stator_frame(j),output_pitch(family(i)),30,
       i==2||i==9?10:8);
}
module shank_part(i) {
 side=i==3?1:-1;
 truss(output_frame(i),T([60,125*side,241]),48,30,10);
}
module distal_part(i) {
 side=i==18?1:-1;
 truss(output_frame(i),T([116.5,320*side-4*side,730])*RX(90*side),30,30,8);
}
module pelvis() {
 truss(stator_frame(0),stator_frame(6),30,30,10);
 truss(stator_frame(7),stator_frame(6),30,30,10);
}
module torso_frame() {
 truss(output_frame(13),stator_frame(14),36,30,10);
 truss(output_frame(13),stator_frame(21),36,30,10);
 // Tie both shoulder mounts: original CNC cross brace.
 truss(stator_frame(14),stator_frame(21),30,30,8);
}
module generic_deck(w=300,h=210,t=2) {
 linear_extrude(t) difference() {
  offset(r=6) offset(delta=-6) square([w,h],center=true);
  for(x=[-w/2+20:20:w/2-20],y=[-h/2+20:20:h/2-20])
   translate([x,y]) hull(){translate([-6,0]) circle(d=3.2);translate([6,0]) circle(d=3.2);}
 }
}
module selected_body_part(name) {
 for(f=["AKH","AK80","AK60","AK45"]) {
  if(name==str("STATOR-",f)) body_stator(f);
  if(name==str("ROTOR-",f)) body_rotor(f);
 }
 for(pair=links) if(name==str("LINK-",pair[0],"-",pair[1])) link_part(pair[0],pair[1]);
 if(name=="SHANK-L") shank_part(3);
 if(name=="SHANK-R") shank_part(10);
 if(name=="DISTAL-L") distal_part(18);
 if(name=="DISTAL-R") distal_part(25);
 if(name=="PELVIS") pelvis();
 if(name=="TORSO") torso_frame();
 if(name=="DECK") generic_deck();
}
module complete_body() {
 color("#9aadb5") pelvis();
 for(i=drives) {
  f=family(i); m=motor_data(f);
  multmatrix(stator_fk(i)) {
   if(show_purchased) motor(f);
   color("#b9cbd1") rotate([0,0,stator_angle(i)]) translate([0,0,-m[2]]) body_stator(f);
   color("#c59d71") rotate([0,0,qbody[i]]) body_rotor(f);
  }
 }
 for(pair=links) color("#afc1c8") multmatrix(rotor_fk(pair[0])*inv(pose(pair[0]))) link_part(pair[0],pair[1]);
 for(i=[3,10]) {
  multmatrix(rotor_fk(i)*inv(pose(i))) {
   color("#afc1c8") shank_part(i);
   translate([60,i==3?125:-125,241])
    translate([0,0,-81]) rotate([0,-qbody[i==3?4:11],0]) translate([-78,0,-90])
     rotate([-qbody[i==3?5:12],0,0]) translate([0,0,-70]) ankle([qbody[i==3?4:11],qbody[i==3?5:12]]);
  }
 }
 for(i=[18,25]) multmatrix(rotor_fk(i)*inv(pose(i))) {
  color("#afc1c8") distal_part(i);
  translate([60,i==18?320:-320,730]) if(i==18) wrist([qbody[19],qbody[20]]);
   else mirror([0,1,0]) wrist([-qbody[26],-qbody[27]]);
 }
 color("#afc1c8") multmatrix(rotor_fk(13)*inv(pose(13))) torso_frame();
}
if(mode=="body") complete_body();
if(mode=="body-part") selected_body_part(body_part);
