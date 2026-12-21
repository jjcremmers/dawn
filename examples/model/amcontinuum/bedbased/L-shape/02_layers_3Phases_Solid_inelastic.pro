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
      // layerTimeIncrement = 30; 	// s (Agglomerated cooling time)

      power = 10000.0;  // W (physical max source power)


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
      convCoefficient    = 1.5e-15; //  W/(mm^2*K)  (≈15 W/(m^2*K))
      emissivity         = 0.0;   // dimensionless
      chamberTemperature = 353.15; // K (≈80 °C)
      baseTemperature    = 353.15; // K (≈80 °C)
      bedTemperature = 352.15;
    };

    //------------------------------------------------------
    // Material Definition
    //------------------------------------------------------
    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
     type = "TempDepPhaseTransPowderMeltSolid";


    //------------------------------------------------------
    // Solid
    //------------------------------------------------------

      // --- Mechanical Properties ---
      solidb_Emod             = 114000.0;   // GPa
      solidb_Pois             = 0.33;       // -
      solidb_thermalExpansion = 9.0e-6;    // 1/K
      solidb_initTemp               = 293.15;     // K (reference temperature)
      solidb_viscosity = 0.0;
      solidb_latentHeat = 0.0;
      solidb_refTemp = 0.0;
      solidb_hmod = 0.0;
      solidb_sigy = 1000000.0;
      // --- Thermal Properties ---
      solidb_specificHeatCapacity = 565000.0;  //  J/(kg*K)
      solidb_thermalConductivity  = 0.0067;    // W/(m*K)
      solidb_density              = 4.43e-6;   // 4430 kg/m^3

    //------------------------------------------------------
    // Melt
    //------------------------------------------------------

      // --- Mechanical Properties ---
      melt_Emod             = 114000.0;   // GPa
      melt_Pois             = 0.33;       // -
      melt_thermalExpansion = 9.0e-6;     // 1/K
      melt_initTemp         = 293.15;     // K (reference temperature)

      melt_viscosity = 10.0e5;
      melt_latentHeat = 0.0;
      melt_refTemp = 0.0;
      melt_hmod = 0.0;
      melt_sigy = 0.0;

      // --- Thermal Properties ---
      melt_specificHeatCapacity = 565000.0;   //  J/(kg*K)
      melt_thermalConductivity  = 0.0067;    //  W/(m*K)
      melt_density              = 4.43e-6;   // 4430 kg/m^3)



       //------------------------------------------------------
    // Powder
    //------------------------------------------------------

      // --- Mechanical Properties ---
      powder_Emod             = 114000.0;   // GPa
      powder_Pois             = 0.33;       // -
      powder_thermalExpansion = 9.0e-6;     // 1/K
      powder_initTemp               = 293.15;     // K (reference temperature)

      powder_viscosity = 0.0;
      powder_latentHeat = 0.0;
      powder_refTemp = 0.0;
      powder_hmod = 0.0;
      powder_sigy = 0.0;

      // --- Thermal Properties ---
      powder_specificHeatCapacity = 565000.0;  // J/(kg*K)
      powder_thermalConductivity  = 0.0067;    //  W/(m*K)
      powder_density              = 4.43e-6;   //  kg/m^3

	meltingPoint = 1923.0;
	solidusPoint = 1960.0;
	dissipation_eta = 0.0;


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

  deltat    = 0.1;  // s
  endTime   = 25.0; // s
  fixedStep = true; // fixed timestep
  //fixedStep = false; // allows adaptive stepping
  //restartMaxIter = true;
};


vtk =
{
  type = "AMVTKWriter";
  interval = 2;
  // allData = true;  // include surface elements, etc.
  prefix = "output/$(CASE_NAME)";
};

