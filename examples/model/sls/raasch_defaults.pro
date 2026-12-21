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
      type     = "SLS";
      elements = "all";

      AspectRatioCutOff = 3.0;

      condensation = true;
    
      thickShape = 
      {
        ipCount = 2;
      };
    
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
  overlap = 0;
  mapFile = "$(CASE_NAME).map";
};

modules = [ "solv" , "vtk" , "gnu" , "h5" ];

solv =
{
  type = "LinearSolver";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "SparseLU";
  };

  solver =
  {
    type = "CG";
    //precon.type = "ILUd";
  };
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
