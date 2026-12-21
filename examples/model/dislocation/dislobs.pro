// Discrete dislocation plasticity: a 12 x 4 micron strip in tension
// with one Frank-Read source and one point obstacle on the same slip
// plane (slip system 0, at 30 degrees). The negative dislocations of
// the source glide towards the obstacle, are pinned and form a pile-up
// until the resolved shear stress exceeds the obstacle strength.
//
// Units: micrometre, second, MPa.
//
// The left and right edges move apart with 1.0e4 micron/s; the model
// SmallStrainDisloc prescribes these displacements itself (node table
// "prescribedDisplacements" in the .dat file, scaled with the load
// factor lambda = t of the solver). Do not prescribe the same dofs in
// the solver or with <NodeConstraints>.
//
// Output:
//   $(CASE_NAME).gnu   time, mean strain and mean stress
//   $(CASE_NAME).disl  dislocation positions every 100 steps
//   $(CASE_NAME)_t*.vtu total, hat and tilde stresses and displacements

input =
{
  file = "$(CASE_NAME).dat";
};

model =
{
  type        = "Matrix";
  matrix.type = "Sparse";

  model =
  {
    type   = "Multi";
    models = [ "disl" ];

    disl =
    {
      type     = "SmallStrainDisloc";
      elements = "all";

      material =
      {
        emod    = 7.0e4;      // Young's modulus
        poisson = 0.33;
        burgers = 2.5e-4;     // b = 0.25 nm
        tnuc    = 1.0e-8;     // nucleation time
        lann    = 1.5e-3;     // annihilation distance, 6 b
        drag    = 1.0e-10;    // B = 1.0e-4 Pa s
        vcutoff = 2.0e7;      // 20 m/s
      };

      slipSystems =
      {
        angles = [ 30.0 , 150.0 ];  // degrees, numbered from 0
      };

      sources =
      {
        coords      = [ -0.47674 , 3.1744 ];
        slipSystems = [ 0 ];
        strength    = [ 45.471 ];
      };

      // The obstacle must lie on the slip plane of the source, within
      // planeTolerance (default: one Burgers vector).

      obstacles =
      {
        coords      = [ -4.806867019 , 0.6744 ];
        slipSystems = [ 0 ];
        strength    = 150.0;
      };

      output =
      {
        file     = "$(CASE_NAME).disl";
        interval = 50;
      };
    };
  };
};

modules = [ "solv" , "gnu" , "vtk" ];

solv =
{
  type = "LinearModule";

  solver =
  {
    type = "LU";
  };

  lambda    = "t";
  fixedStep = true;
  deltat    = 5.0e-10;
  endTime   = 2.5e-6;
};

gnu =
{
  type = "GnuplotModule";

  file   = "$(CASE_NAME).gnu";
  labels = [ "time" , "strain" , "stress" ];

  time =
  {
    type = "time";
  };

  // mean strain: ( u_right - u_left ) / 12 = u_right / 6 (symmetric)

  strain =
  {
    type   = "displacement.x";
    nodes  = 9;
    factor = 0.166666666667;
  };

  // mean stress: resultant force on the right edge / height

  stress =
  {
    type      = "reaction.x";
    nodeGroup = "right";
    factor    = 0.25;
  };
};

vtk =
{
  type     = "VTKWriter";
  prefix   = "$(CASE_NAME)";
  interval = 500;
};
