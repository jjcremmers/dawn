input =
{
  file = "gradslsdamage.dat";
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
    models = [ "cont" , "load" ];

    cont =
    {
      type     = "GradSLS";
      elements = "all";
      condensation = false;

    Material = "Aluminium";

    Aluminium =
    {
        type = "DamageIsotropic";
        Emod = 2.0e4;
        Pois = 0.2; 
        Toughness   = 0.0125;
        Sult = 2.0;  
    }; 
   };


    load =
    {
       type      = "PointLoad";
       loadTable = "load1";
       loadCase  = "case1";	
    };

   
  };
};

modules = [ "solv" , "vtk" , "gnuplot" ];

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
  };

  convergence =
  {
    type = "residue";
    precision = 1.0e-4;
  };

  mainLoad = 
  {
    prescribedState = "load1";
    fixedStepSize   = true;
    lambda          = 0.0005;
    maxLambda       = 0.03;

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

  elements = "all";

  prefix = "$(CASE_NAME)";
};


gnuplot =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispy" , "int" , "load" ];

  dispy =
  {
    type = "state";
    nodes = 645;
    component = "dx";
    factors = 1.0;
  };

  int =
  {
    type = "intforce";
    nodes = [161,403,564,242,645,806]; 
    component = "dx";
  };

  load =
  {
    type = "loadfactor";
  };

  meth =
  {
    type = "method";
  };
};

test =
{
  name      = "SLS gradient damage";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 3.0000e-02 , 1.0776e+01 , 3.0000e-02 ];
  author    = "joris";
};




