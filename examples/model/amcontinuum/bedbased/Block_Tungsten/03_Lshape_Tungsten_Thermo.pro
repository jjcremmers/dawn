//----------------------------------------------------------
//  Additive Manufacturing (LPBF) Thermo-Mechanical Model
//  using ThermoElastic framework with stdmultiphysics=false
//  Units: mm, s, N   (Temperature in K)
//  @ Isabelle Noll
//----------------------------------------------------------

input =
{
  file = "01_layers.dat";
};

debug =
{
  noiseLevel = 0;
};

model =
{
  type  = "Matrix";

  matrix.type = "Sparse";
  matrix.findSuperNodes = true;
  matrix.symmetric      = true;

  model =
  {
    type     = "AMThermoCont";
    elements = "all";
    AMType   = "BedBased";

    //------------------------------------------------------
    // Printing / Process Parameters
    //------------------------------------------------------

    processStrategy =
    {
      file = "02_Lshape.gcode";

      // --- Consistent units: mm, s, N ---
      elementSize = 0.02;	// mm
      length      = 10.0;	// mm
      width       = 10.0;	// mm
      layerThickness = 0.05;  	// mm

      power = 900.0;  // W (physical max source power)


      source =
      {
        type = "spherical";
        radius    = 0.04; 	// mm
      };
    };

    //------------------------------------------------------
    // Thermal Boundary Conditions
    //------------------------------------------------------
    thermalBoundaryConditions =
    {
      convCoefficient    = 1.5e-10; // neglect influence
      emissivity         = 0.0; // neglect influence
      chamberTemperature = 100.0; // C
      baseTemperature    = 800.0; //C
      bedTemperature 	 = 353.15; // c
    };

    //------------------------------------------------------
    // Material Definition
    //------------------------------------------------------
    Material = ["Tungsten"];

    Tungsten =
    {
     type = "ThermoStandard3Phases";
	// 900 W heat source of laser beam

     // --- Thermal Properties ---
     // solid
     thermalConductivity  = 86.99e-3;
     specificHeatCapacity = 276.1e3;
     density 		 = 17930.0e-9;
    };
  };
};


//----------------------------------------------------------
//  Solver / Output Settings
//----------------------------------------------------------
modules = [ "solv" , "vtk" ];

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

  convergence =
  {
    type = "state"; // checks for incremental solution vector (state)
  };

  deltat    = 0.0001;  // s
  endTime   = 5.0; // s
  fixedStep = true; // fixed timestep
  //fixedStep = false; // allows adaptive stepping
  //restartMaxIter = true;
};


vtk =
{
  type = "AMVTKWriter";
  interval = 10;
  // allData = true;  // include surface elements, etc.
  prefix = "output/$(CASE_NAME)";
};
