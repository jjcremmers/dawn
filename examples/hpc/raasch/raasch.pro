input =
{
  file = "$(CASE_NAME).dat";
};

model =
{  
  type  = "Matrix";

  model =
  {
    type  = "Multi";
    models = [ "mech" , "load" ];

    load =
    {
      type      = "DistributedLoad";
      elements  = "surface";
      
      resultantForce = [ 0.,0.,-1.];
            
      loadCase  = "mainLoad";
    };
    
    mech =
    {
      type     = "SmallStrainCont";
      elements = "bulk";
    
      Material = "Aluminium";

      Aluminium =
      {
        type = "IsoFull";
        Emod = 3300.0;
        Pois = 0.35;
      };
    };
  };
};

mpart =
{
  overlap = 1;
  mapFile = "$(CASE_NAME).map";
};

modules = [ "solv" , "hdf5" , "vtk" ];

solv =
{
  type = "LinearSolver";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  // GMRES with a two-level preconditioner (ILUd per process plus a
  // rigid-body coarse space) converges in serial and in parallel runs.
  // CG and GMRES with ILUd alone do not converge for this thin hook.

  solver =
  {
    type = "GMRES";

    precon =
    {
      type = "Dual";

      precon0 =
      {
        type = "Coarse";
        restrictor.type = "RigidBody";
      };

      precon1 =
      {
        type = "ILUd";
        reorder = true;
      };
    };
  };

  loadCases = ["mainLoad"];

  mainLoad =
  {
      loadFactor = "t";
  };

  endTime = 1.0;
  loadFactor = "t";
  deltat    = 0.1;
  endTime   = 1.0;  
  fixedStep = true;
};

hdf5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";
}; 

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
}; 