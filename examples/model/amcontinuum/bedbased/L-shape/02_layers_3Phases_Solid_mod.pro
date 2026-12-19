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
      // layerTimeIncrement = 30; 	// s not used - dewell time in GCODE used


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
      convCoefficient    = 1.5e-10; // neglect influence //1.5e-5; //  W/(mm^2*K)  (≈15 W/(m^2*K))
      emissivity         = 0.0; // neglect influence // 0.93;   // dimensionless
      chamberTemperature = 353.15; // K (≈80 °C)
      baseTemperature    = 353.15; // K (≈80 °C)
      bedTemperature 	 = 353.15; // K (≈80 °C)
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
      solid_Emod             = 114000.0;   // N/mm^2  (114 GPa)
      solid_Pois             = 0.33;       // -
      solid_thermalExpansion = 9.0e-6;     // 1/K
      solid_Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      solid_specificHeatCapacity = 565000.0;  // N*mm/(kg*K)  = 565 J/(kg*K) in mm,s,N system
      solid_thermalConductivity  = 0.0067;    // W/(mm*K)     = 6.7 W/(m*K)
      solid_density              = 4.43e-6;   // kg/mm^3       (4430 kg/m^3)

    //------------------------------------------------------
    // Melt
    //------------------------------------------------------

      // --- Mechanical Properties ---
      melt_Emod             = 114000.0;   // N/mm^2  (114 GPa)
      melt_Pois             = 0.33;       // -
      melt_thermalExpansion = 9.0e-6;     // 1/K
      melt_Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      melt_specificHeatCapacity = 565000.0;  // N*mm/(kg*K)  = 565 J/(kg*K) in mm,s,N system
      melt_thermalConductivity  = 0.0067;    // W/(mm*K)     = 6.7 W/(m*K)
      melt_density              = 4.43e-6;   // kg/mm^3       (4430 kg/m^3)// --- Mechanical Properties ---



       //------------------------------------------------------
    // Powder
    //------------------------------------------------------

      // --- Mechanical Properties ---
      powder_Emod             = 114000.0;   // N/mm^2  (114 GPa)
      powder_Pois             = 0.33;       // -
      powder_thermalExpansion = 0.0;     // 1/K
      powder_Tg               = 293.15;     // K (reference temperature)

      // --- Thermal Properties ---
      powder_specificHeatCapacity = 565000.0;  // N*mm/(kg*K)  = 565 J/(kg*K) in mm,s,N system
      powder_thermalConductivity  = 0.0067;    // W/(mm*K)     = 6.7 W/(m*K)
      powder_density              = 4.43e-6;   // kg/mm^3       (4430 kg/m^3)// --- Mechanical Properties ---

	meltingPoint = 1923.0;


    };
  };
};


//----------------------------------------------------------
//  Solver / Output Settings
//----------------------------------------------------------
modules = [ "solv" , "vtk", "hdf5" ];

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


hdf5=
{
	type = "HDF5Writer";
	interval = 1;
        prefix = "output/$(CASE_NAME)";
}
