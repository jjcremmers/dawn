include "raasch_defaults.pro";

test =
{
  name      = "Raasch 8 node 4x32";
  type      = "fast";
  precision = 1e-4;
  compare   = [ 4.839 , 1.000 ];
  author    = "joris";
};
