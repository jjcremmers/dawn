// Cohesive material test: the Xu-Needleman law is opened past its peak
// traction, unloaded to zero opening and reopened until it fails completely.
//
//   dawn-mattest cohesive.pro

material = "Glue";

Glue =
{
  type      = "XuNeedleman";
  Toughness = 0.1;          // fracture toughness Gc
  Tultimate = 1.0;          // tensile strength
};

load =
{
  // Displacement jumps [ normal , shear ]. The peak traction is reached at a
  // normal opening of Gc / ( e * Tultimate ) = 0.037.

  jump1 = [ 0.05 , 0.0 ];   // open past the peak
  jump2 = [ 0.0  , 0.0 ];   // unload along the secant to the origin
  jump3 = [ 0.2  , 0.0 ];   // reopen until complete separation
  steps = 20;               // increments per segment
};

output = { fileName = "mattest_cohesive.out"; };

check = { tangent = true; };  // compare the tangent with finite differences
