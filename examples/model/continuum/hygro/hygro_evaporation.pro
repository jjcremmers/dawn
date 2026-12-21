input =
{
  file = "hygro_surface_flux2D.dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type   = "Multi";
    models = [ "bulk" , "flux" ];

    bulk =
    {
      type      = "HygroCont";
      elements  = "BulkElems";
      transient = true;

      Material = "Mat";

      Mat =
      {
        type = "HygroStandard";
        hygroCapacity     = 0.7;
        hygroConductivity = 0.020;
      };
    };

    flux =
    {
      type = "HygroNeumann";
      elements = "TopSurface";
      hygroFlux = -0.01;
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
  labels = [ "time" , "humidityMid" , "humidityTop" ];

  humidityMid =
  {
    type = "state";
    node = 5;
    component = "humidity";
  };

  humidityTop =
  {
    type = "state";
    node = 8;
    component = "humidity";
  };
};
