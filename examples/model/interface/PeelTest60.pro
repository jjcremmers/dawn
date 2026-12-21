input =
{
  file = "PeelTest60.dat";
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
    models = [ "cont" , "interface"];
       
    cont =
    {
      type     = "SmallStrainCont";
      elements = "ContElem";

      Material = "Mat1";

      Mat1 =
      {
        type = "PlaneStrain";
        Emod = 100.; //[MPa] 
        Pois = 0.3;
      };
    };

    interface =
    {
      type = "Interface";
            
      elements = "InterfaceElem";
      
      Material = "Adhesive";

      Adhesive = 
      {
        type = "XuNeedleman";
        Toughness = 0.1; 
        Tultimate = 1.0; 
      };
    }; 
  };
};

modules = ["solv", "h5", "vtk" ];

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
    type = "Skyline";
    useThreads = true;
  };

  loadCases = [ "case1" ];

  case1 = 
  {
    prescribedState = "disp";  
  };

  method    = "Total";
  precision = 1.0e-6;
  maxIter   = 50;
  
  completeRestart = true; 
  
  endTime = 1.0;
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

   material        =
       {
         specular      = "white";
         shininess     = 100.000;
       };


   plugins = [ "colors" ];

    color = [ 0.1 ,0.1 , 0.8 , 0.2 ];
    colors =
    {
      type = "MeshColorView";

      data = "state";
    };
  };
};


vtk =
{
  type = "VTKWriter";

  prefix = "$(CASE_NAME)";
};


gnuplot =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispy" , "loady" ];

  dispy =
  {
    type      = "state";
    nodeGroup = "TopLoad";
    component = "dy";
    factor    = 1.0;
  };

  loady =
  {
    type = "intforce";
    nodeGroup = "TopLoad";
    component = "dy";
    factor    = 1.0;
  };
};

h5 =
{
  type = "HDF5Writer";

  prefix = "$(CASE_NAME)";
};

test =
{
  name      = "Double cantilever beam load control";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 2.5000e+00 , 6.8800e-02 ];
  author    = "Joris";
};







