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
      layerTimeIncrement = 30; 	// s (Agglomerated cooling time)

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
      //convCoefficient    = 1.5e-5; //  W/(mm^2*K)  (≈15 W/(m^2*K))
      emissivity         = 0.5;   // dimensionless
      chamberTemperature = 353.15; // K (≈80 °C)
      baseTemperature    = 353.15; // K (≈80 °C)
    };

    //------------------------------------------------------
    // Material Definition
    //------------------------------------------------------
    Material = ["Ti6Al4V"];

    Ti6Al4V =
    {
     type = "TempDepPhaseTrans3Phases";


    //------------------------------------------------------
    // Solid
    //------------------------------------------------------

      // --- Mechanical Properties ---
      solid_Emod             = 114.0;   // GPa
      solid_Pois             = 0.33;       // -
      solid_thermalExpansion = 0.000011;     // 1/K
      solid_Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      solid_specificHeatCapacity = 565.0;  //  J/(kg*K)
      solid_thermalConductivity  = 6.8;    // W/(m*K)
      solid_density              = 4430.0;   // 4430 kg/m^3

    //------------------------------------------------------
    // Melt
    //------------------------------------------------------

      // --- Mechanical Properties ---
      melt_Emod             = 1.4;   // GPa
      melt_Pois             = 0.33;       // -
      melt_thermalExpansion = 0.000011;     // 1/K
      melt_Tg               = 1923.15;     // K (reference temperature)

      // --- Thermal Properties ---
      melt_specificHeatCapacity = 714.0;  //  J/(kg*K)
      melt_thermalConductivity  = 30.8;    //  W/(m*K)
      melt_density              = 3009.0;   // 4430 kg/m^3)



       //------------------------------------------------------
    // Powder
    //------------------------------------------------------

      // --- Mechanical Properties ---
      powder_Emod             = 10.4;   // GPa
      powder_Pois             = 0.33;       // -
      powder_thermalExpansion = 0.000011;     // 1/K
      powder_Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      powder_specificHeatCapacity = 714.0;  // J/(kg*K)
      powder_thermalConductivity  = 5.8;    //  W/(m*K)
      powder_density              = 2009.0;   //  kg/m^3

	meltingPoint = 1923.0;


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

