convCoefficient     = 0.025;
emissivity          = 0.7;
chamberTemperature  = 313.0;
baseTemperature     = 383.0;
bedTemperature      = 383.0;
baseConvCoefficient = 100.0;

evaporation =
{
  gasConstant = 8314.462618;
  moleFractions = [0.6, 0.4];
  gammas = [1.0, 1.0];
  molarMasses = [4.787e-5, 2.698e-5];
  latentHeats = [8.8e12, 1.38e13];
  A = [22946.0, 16379.0];
  B = [4.581, 3.979];
  C = [-0.373, -0.335];
};
