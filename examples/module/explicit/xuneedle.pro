input.file    = "xuneedle.dat";
input.verbose = true;

constrainer.type = "Point";
constrainer.mode = "Direct";

reorderDofs = false;

model =
{
  type  = "Matrix";
  model =
  {
    type     = "SmallStrainCont";
    elements = "all";

    Material = "Aluminium";

    Aluminium =
    {
      type = "PlaneStrain";
      Emod = 3.24e9;
      Pois = 0.35;
      rho  = 1190.0;
    };
  };
};

modules = [ "explicit" , "vtk" , "gnu" , "h5" ];

explicit = 
{
  type = "ExplicitSolver";

  solver = 
  {
    type = "Lumped";
  };

  loadCases = [ "case1" ];

  case1 = 
  {
    prescribedVelocities = "pres1";
    lambda = "10.0*t/1.0e-7*(t<1.0e-7)+10.0*(t>=1.0e-7)";
  };

  fixedStep = true;
  deltat = 1.0e-8;
  endTime = 5.0e-6;
}; 

vtk =
{
  type = "VTKWriter";

  prefix   = "$(CASE_NAME)";
  interval = 50;
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "time" , "disp" , "energy" ];

  time =
  {
    type = "time";
  };
  
  disp =
  {
    type = "state";
    node = 1641;
    component = "dy";
    factor = 1.0;
  };
  
  energy = 
  {
    type = "energy";
  };
};

contour =
{
  type = "ContourWriter";
  
  nodeGroup = "left";

  prefix = "$(CASE_NAME)";
  
  interval = 50;
};

h5 =
{ 
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";
  interval = 50;
};

test =
{
  name      = "XuNeedleman patch test";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 3e-06, 2.7252e-05, 3.1008 ];
  author    = "joris";
};

