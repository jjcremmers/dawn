include "defaults.pro";

solv.dissipationControl.method = "classic";

test =
{	
  name      = "Lorentz-Badel_interface_elements_linearDamage";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 0.1399 , 0.2273 ];
  author    = "joris";
};	


