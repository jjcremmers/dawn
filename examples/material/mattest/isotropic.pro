material = "Steel";

Steel =
{
  type = "Isotropic";

  Emod = 210000.0;
  Pois = 0.30;
};

load =
{
  strain0 = [ 0.0 , 0.0 , 0.0 , 0.0 , 0.0 , 0.0 ];
  strain1 = [ 0.001 , 0.0 , 0.0 , 0.0 , 0.0 , 0.0 ];

  temp0   = 293.15;
  temp1   = 293.15;

  endtime = 10.0;
  dtime   = 1.0;
};

output =
{
  fileName = "mattest_isotropic.out";
  prefix   = "Steel";
  interval = 1;
};
