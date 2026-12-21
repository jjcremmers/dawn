include "raasch_defaults.pro";

info.tip.node = 129;
gnu.disp.nodes = 129;

test =
{
  name      = "Raasch 8 node 16x128";
  precision = 1e-4;
  compare   = [ 4.976 , 1.000 ];
  author    = "joris";
};
