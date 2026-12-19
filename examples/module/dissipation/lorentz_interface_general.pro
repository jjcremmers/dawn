include "defaults.pro";

solv.dissipationType="general";

test =
{	
  name      = "Lorentz-Badel_interface_elements_generalDissipation";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 0.13966, 0.2313 ];
  author    = "joris";
};


