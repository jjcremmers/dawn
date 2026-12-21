// A material file: only the material block, as it can be included in an
// analysis. Test it with a separate load file:
//
//   dawn-mattest steel.pro uniaxial.pro

Steel =
{
  type = "Isotropic";
  Emod = 210000.0;
  Pois = 0.30;
};
