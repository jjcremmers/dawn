input =
{
  file = "hygro3D.dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type      = "HygroCont";
    elements  = "all";
    transient = true;

    Material = "Mat";

    Mat =
    {
      type = "HygroStandard";
      hygroCapacity     = 0.7;
      hygroConductivity = 0.020;
    };
  };
};

modules = [ "solv" , "vtk" , "h5" , "gnu" ];

h5 =
{
  type = "HDF5Writer";
  prefix = "$(CASE_NAME)";
};

solv =
{
  type = "NonlinearModule";

  solver =
  {
    type = "LU";
  };

  lambda    = "t/25";
  fixedStep = true;
  deltat    = 1.0;
  endTime   = 25.0;
};

vtk =
{
  type = "VTKWriter";
  prefix = "$(CASE_NAME)";
  format = "ascii";
};

gnu =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";
  labels = [ "time" , "humidityMid" ];

  humidityMid =
  {
    type = "state";
    node = 15;
    component = "humidity";
  };
};
