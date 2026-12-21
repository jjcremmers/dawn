solv =
{
  type = "NonlinearSolver";
  maxIter = 15;            // archive: 30 (converged steps need <= 12)
  optIter = 6;

  solver =
  {
    type = "AGMRES";
    precon = "ILUd"{};
  };

  convergence =
  {
    type = "state";
    precision = 1.0e-5;
  };

  deltat = 1e-5;          // initial time step (archive: 1e-6)
  endTime = 0.05;
  fixedStep = false;
  restartMaxIter = true;
  maxDeltat = 0.1;
  minDeltat = 1e-7;
};
