input =
{
  file = "PeelTest60diss.dat";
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
    models = [ "cont" , "interface" , "load" ];
       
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
    
    load =
    {
      type      = "PointLoad";
      loadTable = "load";
      loadCase  = "mainLoad";	
    };
  };
};

modules = ["solv", "gnuplot", "vtk" ];

solv  =  
{
  type = "DissipationPathFollowModule";
  switchEnergy = "1.0e-4";  

  forceControl  =
  {
    constantSteps = false;
    optIter = 5;
    maxIter = 8;
  };

  dissipationControl  =
  {
    constantSteps = false;
    method = "general";
    maxTau  = 0.01; 
    optIter = 10;
    maxIter = 15;
    maxDeltat = 10.0;
    minDeltat = 1.0e-3;
    initFactor = 0.1;
    maxRestartInc = 2;
    maxRestartTotal = 100;
  };  
  
  constrainer  =
  {
    type  =  "Point";
    mode  =  "Filter";
  };

  matrix.type  =  "Sparse";

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};

    //type = "Skyline";
  };


  convergence  =
  {
    type  =  "state";
    precision  =  1.0e-4;
    precisionDiss = 1.0e-3;
  };

  mainLoad  =  
  {
    lambda = "0.1";
    maxLambda = "1000.0";
  };

  maxStep = 200;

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

  labels =[ "dispy" , "loady" , "dissipati" ];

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

  dissipati =
  {
    type = "Dissip";
    nodeGroup  =  "InterfaceNodes";
  };
};

contour =
{
  type = "ContourWriter";

  labels = [ "disp_dx" , "disp_dy" ];

  disp_dx =
  {
    type      = "state";
    component = "dx";
  };

  disp_dy =
  {
    type      = "state";
    component = "dy";
  };
 
  prefix = "$(CASE_NAME)-contour";
    
  dofType = "dx";
  component = "dy";
  field = "state";
 
  nodeGroup  = "InterfaceNodes";

  centre = [0.0,0.0];
};

test =
{
  name      = "Double cantilever beam load control";
  type      = "fast";
  precision = 1.0e-4;
  compare   = [ 2.5000e+00 , 6.8800e-02 ];
  author    = "Joris";
};







