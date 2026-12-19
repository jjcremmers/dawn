input =
{
  file = "thin_plate_hygro.dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = false;

  model =
  {
    type   = "Multi";
    models = [ "plate" , "load" ];

    plate =
    {
      type      = "HygroSLS";
      elements  = "Plate";
      transient = true;

      Material = "Mat";

      Mat =
      {
        type = "IsoFull";
        Emod = 2.0e4;
        Pois = 0.30;

        hygroExpansion    = 1.0e-3;
        hygroCapacity     = 0.5;
        hygroConductivity = 0.02;
      };
    };

    load =
    {
      type     = "DistributedLoad";
      elements = "Plate";
      loadCase = "mainLoad";
      pressure = -1.0;
    };
  };
};

modules = [ "solv" , "vtk" , "h5" , "gnu" ];

solv =
{
  type = "NonlinearModule";

  solver =
  {
    type = "LU";
  };

  mainLoad =
  {
    lambda = "1.0";
  };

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

h5 =
{
  type = "HDF5Writer";
  prefix = "$(CASE_NAME)";
  constantMesh = true;
  store = "stateOnly";
};

gnu =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";
  labels = [ "time" , "humidityLeft" , "humidityCenter" , "humidityRight" , "wTip" ];

  humidityLeft =
  {
    type = "state";
    node = 4;
    component = "humidity";
  };

  humidityCenter =
  {
    type = "state";
    node = 5;
    component = "humidity";
  };

  humidityRight =
  {
    type = "state";
    node = 6;
    component = "humidity";
  };

  wTip =
  {
    type = "state";
    node = 9;
    component = "dz";
  };
};
