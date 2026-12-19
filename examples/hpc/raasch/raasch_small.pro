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
      type      = "PointLoad";
      loadTable = "load1";
      loadCase  = "mainLoad";
    };
    
    mech =
    {
      type     = "SmallStrainCont";
      elements = "all";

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

modules = [ "solv" , "vtk" , "h5" ];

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

    endTime = 1.0;
  loadFactor = "t";
  deltat    = 0.05;
  endTime   = 1.0;  
  fixedStep = true;
};

info =
{
  type = "LoadStepInfo";

  interval = 2.0;	

   hotData = [ "tip" ];
 
   tip = 
   {
     node = 129;
     dof  = "dz";
   };
};

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [ "state" ];

  state =
  {
    type = "Vector";
  };

  plugins = "mesh";

  mesh =
  {
    type = "MeshView";
    deformation = "state";

    plugins = [ "colors" ];

    colors =
    {
      type = "MeshColorView";

      data = "state";
    };
  };
};

gnu =
{
  type = "Gnuplot";
  
  prefix = "$(CASE_NAME)";

  labels =[ "disp" , "load" ];

  load =
  {
    type = "loadfactor";
  };

  disp =
  {
    type = "state";
    nodes = 33;
    component = "dz";
    factors = 1.0;
  };

};

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
}; 

h5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";
};
