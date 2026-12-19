input =
{
  file = "RVEmesh3D.dat";
};

model =
{
  type  = "Matrix";
  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type  = "Multi";
    models = [ "fibre" , "rve" ];
    
    fibre =
    { 
      type     = "SmallStrainCont";
      elements = "all";

      Material = "matrix_mat";

      matrix_mat =
      {
        type = "Isotropic";
        Emod = 1000.0;
        Pois = 0.3;
      };
    };

    rve =
    {
      type = "RVE";
   
      Periodic = true;
      MicroFluctuations = false;  

      MacroStrainIncr = [0.0 , 0.01 , 0.0 , 0.0 , 0.0 , 0.0 ];

      loadCase = "load1";
    };
  };
};

modules = [ "solv" , "vtk" , "h5" ];

solv = 
{
  type = "NonlinearSolver";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};
  };

  loadCases = ["load1"];

  load1 =
  {
    lambda = "t";
  };

  deltat    = 1.;
  endTime   = 1.;

  convergence =
  {
    type = "state";
  };
};

h5 =
{ 
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";
};

vtk =
{ 
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};
