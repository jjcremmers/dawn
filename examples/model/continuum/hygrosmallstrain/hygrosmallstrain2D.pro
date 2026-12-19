input =
{
  file = "hygrosmallstrain2D.dat";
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
    models = [ "bulk" , "evap" , "moisture" , "insulated" ];

    bulk =
    {
      type      = "HygroSmallStrainCont";
      elements  = "BulkElems";
      transient = true;

      Material = "Mat";

      Mat =
      {
        type = "PlaneStrain";

        Emod = 1000.0;
        Pois = 0.3;

        hygroExpansion    = 1.0e-3;
        hygroCapacity     = 0.7;
        hygroConductivity = 0.020;
      };
    };

    evap =
    {
      type = "HygroNeumann";
      elements = "EvaporationSurface";
      hygroFlux = -0.01;
    };

    moisture =
    {
      type = "HygroNeumann";
      elements = "MoistureSurface";
      hygroFlux = 0.01;
    };

    insulated =
    {
      type = "HygroNeumann";
      elements = "InsulatedSurface";
      hygroFlux = 0.0;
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
  labels = [ "time" , "humidityMid" , "humidityTop" , "uxTopRight" , "uyTopRight" ];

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

  uxTopRight =
  {
    type = "state";
    node = 9;
    component = "dx";
  };

  uyTopRight =
  {
    type = "state";
    node = 9;
    component = "dy";
  };
};
