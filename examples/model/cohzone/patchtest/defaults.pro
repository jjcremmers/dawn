input.file    = "$(CASE_NAME).dat";

model =
{
  type  = "Matrix";

  model =
  {
    type       = "SmallStrainCohZone";
    kinematics = "mechanical";

    //remesh = false;

    MaterialModels =
    {
      Bulk      =  ["Epoxy","Fibre"];
      Interface =  ["Adhesive"] ;

      include   "materials.dat";
    };

    Regions =  ["fibrereg","epoxyreg"] ;

    fibrereg =
    {
      elements = "Group_16";
      material = "Fibre";
    };

    epoxyreg =
    {
      elements = "Group_17";
      material = "Epoxy";
    };

    Interfaces =
    {
      default = "Adhesive";
    };
  };
};

modules = [ "solv","gnuplot", "vtk"];

solv = 
{
  type = "NonlinearModule";

  constrainer =
  {
    type = "Point";
    mode = "Filter";
  };

  matrix.type = "Sparse";

  solver =
  {
    type = "LU";
  };

  loadCases = ["mainLoad"];

  mainLoad =
  {

  };
};


vtk =
{
  type = "VTKWriter";

//  elementGroup = "Cont";

  prefix = "$(CASE_NAME)";
};







