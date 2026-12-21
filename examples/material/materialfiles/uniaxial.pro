// A load file: uniaxial strain in direction 1, loaded and unloaded. It can be
// combined with any 3D continuum material file:
//
//   dawn-mattest steel.pro uniaxial.pro

load =
{
  strain1 = [ 0.001, 0.0, 0.0, 0.0, 0.0, 0.0 ];
  strain2 = [ 0.0  , 0.0, 0.0, 0.0, 0.0, 0.0 ];
  steps   = 10;
};

check = { tangent = true; };
