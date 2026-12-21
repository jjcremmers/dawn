material = "TiAl";

TiAl =
{
  type = "ThermoElasticTensor";
  
  Emod = 50.4;
  Pois = 0.33;
  thermalExpansion = 0.00011;  
  Tg = 293.0; 
  density = 4309.0;    
  thermalConductivity = 17.8;
  specificHeatCapacity = 714.0;
  initTemp = 293.0; 

};

load =
{ 
  strain0 = [ 0.0 , 0.0 , 0.0 , 0.0 , 0.0 , 0.0 ];
  strain1 = [ 0.1 , 0.0 , 0.0 , 0.0 , 0.0 , 0.0 ];
  
  temp0   = 293.0;
  temp1   = 313.0;
  
  endtime = 5.0;
  dtime   = 1.0;
};

output =
{ fileName = "Thermo_elasticity_Tensor";
  prefix   = "TiAl";
  interval = 1;
};

JJ = 3.14;
