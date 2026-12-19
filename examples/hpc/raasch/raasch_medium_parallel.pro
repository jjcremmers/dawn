include "raasch_defaults.pro";

input.file = "raasch_medium.dat.gz";

modules = [ "solv" , "vtk" ]; 

solv.endTime = 1.0;
solv.loadFactor = "t";
solv.deltat    = 0.1;
solv.endTime   = 1.0;  
solv.fixedStep = true;