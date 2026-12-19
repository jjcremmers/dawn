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
      type     = "ThermoCont";
      elements = "all";
      
      transient = false;

      Material = "fibre_mat";

      fibre_mat =
      {
        type = "TransverseIsotropic";

        E1                    = 100.0e9;    // Pa     //         
        E2                    = 10.0e9;     // Mpa    // Estimate
        nu12                  = 0.2;        //
        G12                   = 150.0e9;    // MPa    // Estimate

        thermalExpansion      = [-1.0e-6,5.0e-6,5.0e-6];    // ppm
        thermalConductivity   = [ 100.0 , 20.0 , 20.0 ];    //    kL 2000 kT
        specificHeatCapacity  = 700.0;
        density               = 2000.0; 
      };
    };
       
    rve =
    {
      type = "RVE";

      method = "ThermalConductivity";	
   
      directionID = 1;
    };
  };
};

modules = [ "solv" , "h5" ];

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
//    prescribedState = "load1";
    type = "time";
  };

  deltat    = 1.e-5;
  endTime   = 1.e-5;

  convergence =
  {
    type = "state";
  };
};

vtk =
{
  type = "VTKWriter";
  
  prefix = "$(CASE_NAME)";
};
  

info =
{
  type = "LoadStepInfo";

   interval = 2.0;

   hotData = [ "tip" ];

   tip =
   {
     node = 3;
     dof  = "dx";
   };
};

h5 =
{
  type = "HDF5Writer";
  
  prefix = "$(CASE_NAME)";
};


