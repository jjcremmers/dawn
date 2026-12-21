input =
{
  file = "$(CASE_NAME).dat";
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
    models = [ "mech" , "load" ];

    load =
    {
      type     = "Debug";
      noiseLevel = 0;
      
      model    =
      {
        type      = "PointLoad";
        loadTable = "load1";
        loadCase  = "mainLoad";
      };
    };
    
    mech =
    {
      type     = "SLS";
      elements = "all";

      Material = "Aluminium";

      Aluminium =
      {
        type = "IsoFull";
        Emod = 1.0e7;
        Pois = 0.333;
        Rho  = 10.0;
      };
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv = 
{
  type = "RiksSolver";

  constrainer =	
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "Skyline";
    useThreads = true;
  }; 

  mainLoad =               
  { 
    loadCase = "case1"; 

    maxLambda = 3000.0; 
  };	

  convergence =
  {
     precision = 1.0e-3;	
  };
};

view =
{
  type = "FemView";

  window.quality = 2;

  dataSets = [ "dispstress" , "state" ];

  state =
  {
    type = "Vector";
  };

  dispstress = 
  {
    type = "Table";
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

      data = "dispstress[S12]";
    };
  };
};

gnu =
{
  type = "Gnuplot";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispA" , "load" , "intf" , "iter" ];

  dispA =
  {
    type = "state";
    nodes = 1100;
    component = "dz";
    factors = -1.0;
  };
  
  load =
  {
    type = "loadfactor";
  };

  intf =
  {
    type = "intforce";
    nodes = 1100;
    component = "dz";
    factors = -1.0;
  };

  iter =
  {
     type = "iter";
  };
};

netcdf =
{
  type ="NetCDFWriter";
  
  prefix = "$(CASE_NAME)";
};

vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
  
  format = "binary";
};

test =
{
  name      = "Channel Section 8 node model";
  type      = "fast";
  precision = 1e-4;
  compare   = [ 0.064419, 50.0, 50.0 ];
  author    = "joris";
};
