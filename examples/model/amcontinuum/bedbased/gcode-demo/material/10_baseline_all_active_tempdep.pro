meltingPoint     = 1903.0;
deltaTemp        = 100.0; 
referenceDensity = 2.665e-9;   // powder density at 293 K, 0.6*4441 kg/m^3 (submitted results: 2.8e-9)
etaZeta = 20.0;
latentHeat = 2.9e11;
latentMode = "apparentCp";

// =========================================================================
// Powder Phase
// =========================================================================
powder_densityFunc              = "(1-0.4) * (-5.13e-5*temp^2 - 0.01935*temp + 4451) * 1.0e-12"; // Assumes 40% porosity (phi=0.40)
powder_thermalConductivityFunc  = "327.6e-6 * temp + 0.079"; 
powder_specificHeatCapacityFunc = "(0.25*temp + 483) * 1.0e6"; 
powder_Emod                     = 120.0; 
powder_Pois                     = 0.33;   
powder_thermalExpansion         = 0.0;
powder_initTemp                 = 273.15;
powder_viscosity                = 0.0;
powder_hmod                     = 0.0;
powder_sigy                     = 0.0;


// =========================================================================
// Solid Phase
// =========================================================================
solid_densityFunc               = "(-5.13e-5*temp^2 - 0.01935*temp + 4451) * 1.0e-12";
solid_thermalConductivityFunc   = "0.012 * temp + 3.3";                              // 
solid_specificHeatCapacityFunc  = "(0.25 * temp + 483) * 1.0e6";                     
solid_EmodFunc                  = "max(1e3, (-102.0 * temp + 1.39e5))";      
solid_Pois                      = 0.33;   
solid_thermalExpansionFunc      = "4.197e-9 * temp + 7.758e-6";
solid_initTemp                  = 1878.0; 
solid_viscosity  		        = 0.1;                                   // penalty parameter
solid_hmod                      = 0.0; 
solid_sigyFunc                  = "max(1.0, -1.117 * temp + 1422.6)";                           // Linear yield stress drop from table



// =========================================================================
// Melt Phase
// =========================================================================
melt_densityFunc                = "(-0.335 * (temp - 1928) + 4108) * 1.0e-12";
melt_specificHeatCapacityFunc   = "(0.513 * (temp - 1928) + 1073) * 1.0e6";
melt_thermalConductivityFunc    = "0.018 * (temp - 1928) + 37";
melt_Emod                       = 1.0;    
melt_Pois                       = 0.45;   
melt_thermalExpansion           = 2.071e-5; 
melt_initTemp                   = 1928.0; 
melt_viscosity                  = 1.0e-4; 
melt_hmod                       = 0.0;
melt_sigy                       = 0.0;
