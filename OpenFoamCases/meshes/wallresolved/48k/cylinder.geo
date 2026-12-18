// Parameters 
D = 0.06;  R = D/2;  Ro = 2*D;
c = Cos(Pi/4);

Nth = 77;                        // points per 90° arc                                            
Nr  = 96;   Rprog = 1.103572;    // radial points in ring                                         
Nl  = 25;  pL = 1.038918;        // upstream                                                      
Nv  = 12;  pV = 1.102908;        // lateral                                                       
Nw  = 77; pW = 1.026131;         // downstream                                                    
Nbl = 19;  pBl = 1.204843;       // points on line between circular arc and boundary laterally    
Nbh = 6;  pBh = 1.000000;        // points on line between circular arc and boundary horizontally 


Tleft = 0.5;
Tright = 20 * D;
Htl = Tleft;
Tw = 0.6;
Htw = Tw / 2;

Point(1) = {0, 0, 0};

// inner circle, 45° points (SE, NE, NW, SW)
Point(2) = { R*c, -R*c, 0};
Point(3) = { R*c,  R*c, 0};
Point(4) = {-R*c,  R*c, 0};
Point(5) = {-R*c, -R*c, 0};
// outer circle, 45° points
Point(6) = { Ro*c, -Ro*c, 0};
Point(7) = { Ro*c,  Ro*c, 0};
Point(8) = {-Ro*c,  Ro*c, 0};
Point(9) = {-Ro*c, -Ro*c, 0};

// bounding box
Point(10) = { -Tleft, -Htw, 0};
Point(11) = { -Tleft,-c*Ro, 0};
Point(12) = { -Tleft,    0, 0};
Point(13) = { -Tleft, c*Ro, 0};
Point(14) = { -Tleft,  Htw, 0};
Point(15) = {-c*Ro,  Htw, 0};
Point(16) = {    0,  Htw, 0};
Point(17) = { c*Ro,  Htw, 0};
Point(18) = {  Tright,  Htw, 0};
Point(19) = {  Tright, c*Ro, 0};
Point(20) = {  Tright,    0, 0};
Point(21) = {  Tright,-c*Ro, 0};
Point(22) = {  Tright, -Htw, 0};
Point(23) = { c*Ro, -Htw, 0};
Point(24) = {    0, -Htw, 0};
Point(25) = {-c*Ro, -Htw, 0};

// inner arcs: right, top, left, bottom
Circle(1) = {2,1,3};
Circle(2) = {3,1,4};
Circle(3) = {4,1,5};
Circle(4) = {5,1,2};
// outer arcs
Circle(5) = {6,1,7};
Circle(6) = {7,1,8};
Circle(7) = {8,1,9};
Circle(8) = {9,1,6};
// radial lines (inner -> outer)
Line(9)  = {2,6};
Line(10) = {3,7};
Line(11) = {4,8};
Line(12) = {5,9};

Reps = Ro/4;

Point(26) = {      -Tleft + Ro + Reps,    0, 0};
Point(27) = {-Tleft + Ro*(1-c) + Reps, Ro*c, 0};
Point(28) = {-Tleft + Ro*(1-c) + Reps,-Ro*c, 0};
Circle(37) = {27, 26, 28};

Point(29) = {    0,       Htw - Ro - Reps, 0};
Point(30) = {-c*Ro, Htw - Ro*(1-c) - Reps, 0};
Point(31) = { c*Ro, Htw - Ro*(1-c) - Reps, 0};
Circle(38) = {31, 29, 30};

Point(32) = {    0,      -Htw + Ro + Reps, 0};
Point(33) = {-c*Ro,-Htw + Ro*(1-c) + Reps, 0};
Point(34) = { c*Ro,-Htw + Ro*(1-c) + Reps, 0};
Circle(39) = {33, 32, 34};

Point(35) = {       Tright - Ro - Reps,    0, 0};
Point(36) = { Tright - Ro*(1-c) - Reps, Ro*c, 0};
Point(37) = { Tright - Ro*(1-c) - Reps,-Ro*c, 0};
Circle(40) = {37, 35, 36};

Point(100) = {-Tleft + Ro*(1-c) + Reps,-Htw, 0};
Point(101) = {-Tleft,-Htw + Ro*(1-c) + Reps, 0};
Point(102) = { Tright - Ro*(1-c) - Reps,-Htw, 0};
Point(103) = { Tright,-Htw + Ro*(1-c) + Reps, 0};
Point(104) = { Tright - Ro*(1-c) - Reps, Htw, 0};
Point(105) = { Tright, Htw - Ro*(1-c) - Reps, 0};
Point(106) = {-Tleft, Htw - Ro*(1-c) - Reps, 0};
Point(107) = {-Tleft + Ro*(1-c) + Reps, Htw, 0};

Point(110) = {-Tleft + Ro*(1-c) + Reps,-Htw + Ro*(1-c) + Reps, 0};
Point(111) = { Tright - Ro*(1-c) - Reps,-Htw + Ro*(1-c) + Reps, 0};
Point(112) = { Tright - Ro*(1-c) - Reps, Htw - Ro*(1-c) - Reps, 0};
Point(113) = {-Tleft + Ro*(1-c) + Reps, Htw - Ro*(1-c) - Reps, 0};

//+
Line(41) = {8, 27};
//+
Line(42) = {27, 13};
//+
Line(43) = {9, 28};
//+
Line(44) = {28, 11};
//+
Line(45) = {8, 30};
//+
Line(46) = {30, 15};
//+
Line(47) = {7, 31};
//+
Line(48) = {31, 17};
//+
Line(49) = {7, 36};
//+
Line(50) = {36, 19};
//+
Line(51) = {6, 37};
//+
Line(52) = {37, 21};
//+
Line(53) = {6, 34};
//+
Line(54) = {34, 23};
//+
Line(55) = {9, 33};
//+
Line(56) = {33, 25};
//+
Line(66) = {21, 20};
//+
Line(67) = {20, 19};
//+
Line(70) = {17, 16};
//+
Line(71) = {16, 15};
//+
Line(100) = {14, 106};
//+
Line(101) = {106, 13};
//+
Line(102) = {11, 101};
//+
Line(103) = {101, 10};
//+
Line(104) = {10, 100};
//+
Line(105) = {100, 25};
//+
Line(106) = {23, 102};
//+
Line(107) = {102, 22};
//+
Line(108) = {22, 103};
//+
Line(109) = {103, 21};
//+
Line(110) = {19, 105};
//+
Line(111) = {105, 18};
//+
Line(112) = {18, 104};
//+
Line(113) = {104, 17};
//+
Line(114) = {15, 107};
//+
Line(115) = {107, 14};
//+
Line(116) = {101, 110};
//+
Line(117) = {110, 33};
//+
Line(118) = {28, 110};
//+
Line(119) = {110, 100};
//+
Line(120) = {103, 111};
//+
Line(121) = {111, 34};
//+
Line(122) = {102, 111};
//+
Line(123) = {111, 37};
//+
Line(124) = {105, 112};
//+
Line(125) = {112, 31};
//+
Line(126) = {104, 112};
//+
Line(127) = {112, 36};
//+
Line(128) = {106, 113};
//+
Line(129) = {113, 30};
//+
Line(130) = {107, 113};
//+
Line(131) = {113, 27};

// wall points at the same y as the arc nodes
wl[] = {13};
wd[] = {25};
wr[] = {21};
wu[] = {17};
For i In {1:Nth-2}
  Point(1000+i)         = {-Tleft, Ro*Sin(3*Pi/4 + (Pi/2)*i/(Nth-1)), 0};
  Point(1000+Nth+i)     = {-Ro*Cos(Pi/4 + (Pi/2)*i/(Nth-1)), -Htw, 0};
  Point(1000+2*Nth+i)   = {Tright, -Ro*Sin(3*Pi/4 + (Pi/2)*i/(Nth-1)), 0};
  Point(1000+3*Nth+i)   = {Ro*Cos(Pi/4 + (Pi/2)*i/(Nth-1)), Htw, 0};
  wl[] += {1000+i};
  wd[] += {1000+Nth+i};
  wr[] += {1000+2*Nth+i};
  wu[] += {1000+3*Nth+i};
EndFor
wl[] += {11};
wd[] += {23};
wr[] += {19};
wu[] += {15};

// one line per segment (13 -> 11), one cell each
For i In {0:Nth-2}
  Line(2000+i) = {wl[i], wl[i+1]};
  Line(2000+Nth+i) = {wd[i], wd[i+1]};
  Line(2000+2*Nth+i) = {wr[i], wr[i+1]};
  Line(2000+3*Nth+i) = {wu[i], wu[i+1]};
  Transfinite Curve {2000+i} = 2;
  Transfinite Curve {2000+Nth+i} = 2;
  Transfinite Curve {2000+2*Nth+i} = 2;
  Transfinite Curve {2000+3*Nth+i} = 2;
EndFor

// left block: arc 7, line 14, wall segments reversed (11 -> 13), line 13 reversed
cl[] = {-37, 42};
cd[] = {-39, 56};
cr[] = {-40, 52};
cu[] = {-38, 48};
For i In {0:Nth-2:1}
  cl[] += {2000+i};
  cd[] += {2000+Nth+i};
  cr[] += {2000+2*Nth+i};
  cu[] += {2000+3*Nth+i};
EndFor
cl[] += {-44};
cd[] += {-54};
cr[] += {-50};
cu[] += {-46};

Curve Loop(5) = {cl[]}; Plane Surface(5) = {5};
Transfinite Surface {5} = {28, 27, 13, 11};
Curve Loop(6) = {cd[]}; Plane Surface(6) = {6};
Transfinite Surface {6} = {34, 33, 25, 23};
Curve Loop(7) = {cr[]}; Plane Surface(7) = {7};
Transfinite Surface {7} = {21, 19, 36, 37};
Curve Loop(8) = {cu[]}; Plane Surface(8) = {8};
Transfinite Surface {8} = {17, 15, 30, 31};

// ring blocks: right, top, left, bottom
Curve Loop(1) = {1, 10, -5, -9};   Plane Surface(1) = {1};
Curve Loop(2) = {2, 11, -6, -10};  Plane Surface(2) = {2};
Curve Loop(3) = {3, 12, -7, -11};  Plane Surface(3) = {3};
Curve Loop(4) = {4, 9,  -8, -12};  Plane Surface(4) = {4};
Curve Loop(9) = {43, -37, -41, 7}; Plane Surface(9) = {9};
Curve Loop(10) = {53, -39, -55, 8}; Plane Surface(10) = {10};
Curve Loop(11) = {51, 40, -49, -5}; Plane Surface(11) = {11};
Curve Loop(12) = {47, 38, -45, -6}; Plane Surface(12) = {12};
Curve Loop(13) = {41, -131, 129, -45}; Plane Surface(13) = {13};
Curve Loop(14) = {43, 118, 117, -55}; Plane Surface(14) = {14};
Curve Loop(15) = {121, -53, 51, -123}; Plane Surface(15) = {15};
Curve Loop(16) = {49, -127, 125, -47}; Plane Surface(16) = {16};
Curve Loop(20) = {104, -119, -116, 103}; Plane Surface(20) = {20};
Curve Loop(21) = {105, -56, -117, 119}; Plane Surface(21) = {21};
Curve Loop(22) = {106, 122, 121, 54}; Plane Surface(22) = {22};
Curve Loop(23) = {107, 108, 120, -122}; Plane Surface(23) = {23};
Curve Loop(24) = {109, -52, -123, -120}; Plane Surface(24) = {24};
Curve Loop(25) = {50, 110, 124, 127}; Plane Surface(25) = {25};
Curve Loop(26) = {124, -126, -112, -111}; Plane Surface(26) = {26};
Curve Loop(27) = {125, 48, -113, 126}; Plane Surface(27) = {27};
Curve Loop(28) = {129, 46, 114, 130}; Plane Surface(28) = {28};
Curve Loop(29) = {130, -128, -100, -115}; Plane Surface(29) = {29};
Curve Loop(30) = {131, 42, -101, 128}; Plane Surface(30) = {30};
Curve Loop(31) = {118, -116, -102, -44}; Plane Surface(31) = {31};

// meshing controls
Transfinite Curve {1,2,3,4,5,6,7,8,37,38,39,40} = Nth Using Progression 1;
Transfinite Curve {9,10,11,12} = Nr Using Progression Rprog;
Transfinite Curve {41, 43, -105, 114, -117, -129} = Nl Using Progression pL;
Transfinite Curve {45, 47, 53, 55, -101, 102, 118, -131, -123, -127, 110, -109} = Nv Using Progression pV;
Transfinite Curve {49, 51, 106, -121, -125, -113} = Nw Using Progression pW;
Transfinite Curve {-46, -48, -54, -56, -103, -119, 
                    130, 100, 108, -111, 126, 122} = Nbl Using Progression pBl;
Transfinite Curve {112, 124, 50, 52, 120, 107, 
                    104, 116, 42, 44, 115, 128} = Nbh Using Progression pBh;
Transfinite Surface {1:4,9:31};
Recombine Surface {:};

thickness = 0.01;
nLayers = 1;

extruded[] = Extrude {0, 0, thickness} {
    Surface{:};
    Layers{nLayers};
    Recombine;
};

eps = 1e-6;

Physical Volume("fluid") = {Volume{:}};

Physical Surface("cylinder") = Surface In BoundingBox{-R-eps,-R-eps,-eps, R+eps,R+eps,thickness+eps};

front[] = Surface In BoundingBox {
    -Tleft-eps, -Htw-eps, -eps,
     Tright+eps,  Htw+eps, eps
};

back[] = Surface In BoundingBox {
    -Tleft-eps, -Htw-eps, thickness-eps,
     Tright+eps,  Htw+eps, thickness+eps
};

Physical Surface("front") = {front[]};
Physical Surface("back") = {back[]};

Physical Surface("left") =
    Surface In BoundingBox {
        -Tleft - eps, -Htw - eps, -eps,
        -Tleft + eps, Htw + eps, thickness + eps
    };

Physical Surface("right") =
    Surface In BoundingBox {
        Tright - eps, -Htw - eps, -eps,
        Tright + eps, Htw + eps, thickness + eps
    };

up[] = Surface In BoundingBox {
    -Tleft - eps, Htw - eps, -eps,
    Tright + eps, Htw + eps, thickness + eps
    };

down[] = Surface In BoundingBox {
    -Tleft - eps, -Htw - eps, -eps,
    Tright + eps, -Htw + eps, thickness + eps
    };

Physical Surface("up") = {up[]};
Physical Surface("down") = {down[]};
