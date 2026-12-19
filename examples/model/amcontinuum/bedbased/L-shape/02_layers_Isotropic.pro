//----------------------------------------------------------
//  Additive Manufacturing (LPBF) Thermo-Mechanical Model
//  using standard Isotropic framework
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
    type     = "AMThermoSmallStrainCont";
    elements = "all";
    AMType   = "BedBased";

    //------------------------------------------------------
    // Printing / Process Parameters
    //------------------------------------------------------

    processStrategy =
    {
      file = "02_Lshape.gcode";

      // --- Consistent units: mm, s, N ---
      elementSize = 0.2;	// mm
      length      = 10.0;	// mm
      width       = 10.0;	// mm
      layerThickness = 0.5;  	// mm (Agglomerated)
      // layerTimeIncrement = 30; 	// s not used - dewell time in GCODE used
	  power = 10000.0; 	// W (physical max source power)

      source =
      {
		type = "spherical";
		radius    = 0.4; 	// mm (Agglomerated radius)
      };
    };


    //------------------------------------------------------
    // Thermal Boundary Conditions
    //------------------------------------------------------
    thermalBoundaryConditions =
    {
      convCoefficient    = 1.5e-10; // neglect influence //1.5e-5; //  W/(mm^2*K)  (≈15 W/(m^2*K))
      emissivity         = 0.0; // neglect influence // 0.93;   // dimensionless
      chamberTemperature = 353.15; // K (≈80 °C)
      baseTemperature    = 353.15; // K (≈80 °C)
      bedTemperature 	 = 353.15; // K (≈80 °C)
    };



    //------------------------------------------------------
    // Material Definition
    // (purely simple thermo elastic solid material for testing)
    //------------------------------------------------------
    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
     type = "Isotropic";

      // --- Mechanical Properties ---
      Emod             = 114000.0;   // N/mm^2  (114 GPa)
      Pois             = 0.33;       // -
      thermalExpansion = 9.0e-6;     // 1/K
      Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      specificHeatCapacity = 565000.0;  // N*mm/(kg*K)  = 565 J/(kg*K) in mm,s,N system
      thermalConductivity  = 0.0067;    // W/(mm*K)     = 6.7 W/(m*K)
      density              = 4.43e-6;   // kg/mm^3       (4430 kg/m^3)
     // HeatCapacity 	   = 2.50295; 	// N/(mm^2*K) cv = ρ * cp (Volumetric Heat Capacity)
    };
  };
};


//----------------------------------------------------------
//  Solver / Output Settings
//----------------------------------------------------------
modules = [ "solv" , "vtk" , "h5"];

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

  deltat    = 0.1;  // s
  endTime   = 25.0; // s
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
  sourceRadius = 0.0003;
};


h5 =
{
  type = "HDF5Writer";
  prefix = "output/$(CASE_NAME)";
  interval = 10;
  constantMesh = false;
  //store = "stateOnly";
};
