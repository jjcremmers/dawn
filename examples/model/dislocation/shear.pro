// Discrete dislocation plasticity: a 2 x 2 micron cell in simple shear
// with randomly distributed sources and obstacles on one slip system
// parallel to the shear direction, with the parameters of section 5 of
// van der Giessen and Needleman (1995):
//
//   mu = 26 GPa, nu = 0.3, b = 0.25 nm, B = 1.0e-4 Pa s, L_e = 6 b,
//   t_nuc = 10 ns, source strength 50 MPa +/- 10 MPa (normal
//   distribution), obstacle strength 150 MPa, slip plane spacing 100 b,
//   shear rate 1.0e4 /s.
//
// Units: micrometre, second, MPa.
//
// Unlike the periodic unit cell of the paper, the left and right faces
// are traction free: dislocations leave the cell through these faces.
// The bottom is fixed and the top moves horizontally with 2.0e4 micron/s.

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
        emod    = 6.76e4;          // E = 2 mu ( 1 + nu )
        poisson = 0.3;
        burgers = 2.5e-4;
        tnuc    = 1.0e-8;
        lann    = 1.5e-3;
        drag    = 1.0e-10;
        vcutoff = 2.0e7;
      };

      slipSystems =
      {
        angles  = [ 0.0 ];
        spacing = 0.025;           // random points lie on these planes
      };

      sources =
      {
        random =
        {
          density   = 25.0;        // per square micron
          strength  = 50.0;        // mean
          deviation = 10.0;        // standard deviation
          seed      = 1;
        };
      };

      obstacles =
      {
        random =
        {
          density   = 50.0;
          strength  = 150.0;       // all obstacles equally strong
          seed      = 2;
        };
      };

      output =
      {
        file     = "$(CASE_NAME).disl";
        interval = 100;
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
  endTime   = 1.0e-6;
};

gnu =
{
  type = "GnuplotModule";

  file   = "$(CASE_NAME).gnu";
  labels = [ "time" , "gamma" , "tau" ];

  time =
  {
    type = "time";
  };

  // shear strain: top displacement / height (node 441: top right corner)

  gamma =
  {
    type   = "displacement.x";
    nodes  = 441;
    factor = 0.5;
  };

  // shear stress: horizontal force on the top / width

  tau =
  {
    type      = "reaction.x";
    nodeGroup = "top";
    factor    = 0.5;
  };
};

vtk =
{
  type     = "VTKWriter";
  prefix   = "$(CASE_NAME)";
  interval = 500;
};
