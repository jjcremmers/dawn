input =
{
  file = "lorentz_interface.dat";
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
    models = [ "cont" , "interface" , "load" , "load2" ];

    cont =
    {
      type     = "SmallStrainCont";
      elements = "ContElem";

      Material = "Aluminium";

      Aluminium =
      {
        type = "PlaneStrain";
        Emod = 20000.;
        Pois = 0.2;
      };
    };

   interface =
   {
     type = "Interface";
     elements = "IntElem";
   
     Material = "XuN";

     XuN = 
     {	
       type = "XuNeedleman";
       Toughness = 0.1;
       Tultimate = 3.0;
       //Dummy     = 1.0e4;
       //History   = false;
     };
   }; 

    load =
    {
       type      = "DistributedLoad";
      
       elements  = "LoadElem";
       traction  = [0.0 , 0.02]; 
       loadCase  = "mainLoad";	
    };

    load2 =
    {
       type      = "DistributedLoad";
      
       elements  = "LoadElem2";
       traction  = [0.0 , -0.02]; 
       loadCase  = "mainLoad";	
    };
  };
};

modules = [ "solv" , "vtk" , "gnuplot" ];

solv = 
{
  type = "DissipationPathFollowSolver";
 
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

  switchEnergy = 0.2;

  mainLoad = 
  {
    lambda = 1.0;
    maxLambda = 10000.0;
  };  
  
  forceControl = 
  {
    constantStep = true;
  };
  
  dissipationControl =
  {
    method = "general";
    maxTau = 0.1;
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

  //elements = "ContElem";

  prefix = "$(CASE_NAME)";
};



gnuplot =
{
  type = "GnuplotModule";

  file = "$(CASE_NAME).gnu";

  labels =[ "dispy" , "load" , "cycle" ];//,"dL","dTau" ];

  dispy =
  {
    type      = "state";
    nodes     = 7;
    component = "dy";
    factor    = 2.0;
  };

  load =
  {
    type = "intforce";
    
    nodeGroup = "LoadElem";
    component = "dy";
    factor    = 0.0005;
  };

  iter =
  {
    type = "iter";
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
 
  prefix = "contour";
    
  dofType = "dx";
  component = "dy";
  field = "state";
 
  nodeGroup  = "interface_contour";

  centre = [-4.0,5.0];
};



