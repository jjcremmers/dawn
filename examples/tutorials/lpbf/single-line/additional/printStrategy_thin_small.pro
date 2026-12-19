type = "gcode";
file = "additional/1line_thin_small.gcode";

elementSize = 0.02;
elementHeight = 0.02;
length = 1.5;
width = 0.5;
layerThickness = 0.05;
power = 116.0e3;

source =
{
  type = "NormalizedGaussianSource";
  radius = 0.04;
  halfWidth = 0.06;
  attenuation = 10.0;
  absorptivity = 0.6;
  
      powerIntegration =
  {
    type = "substep";
    points = 10;
  };
  
};


