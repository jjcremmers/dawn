include "defaults.pro";

solv.dissipationType="nonlinearDamage";

test1 =
{	
  name      = "Lorentz-Badel_interface_elements_nonlinearDamage";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 0.1531 , 0.2605 ];
  author    = "joris";
};


