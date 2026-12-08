package Workstation1_SimScenario1 {
  private import DES::*;
  private import Workstation1::*;

//--- The scenario to be executed -------------------------------
individual item def scenario :> SimScenario {
  attribute ::> description = "A simple workstation simulation scenario";
  attribute ::> timeModel = TimeModelEL::CONTINUOUS;
  attribute ::> timeUnit = "seconds";
  attribute ::> simTime = 3600;  // simulate for 1 hour
  // The system to be simulated (defined with an initial state)
  item redefines soi: SingleWorkStationSystem {
    part ::> workStation := new WorkStation(
        workItems = (), status = WorkStationStatusEL::AVAILABLE);
  }
}

//--- Random Variables -------------------------------
metadata StartEventRecurrence about Arrival {
  distribution = DistributionFunctionEL::EXPONENTIAL;
  parameters = (0.125);  // event rate (lambda)
}
metadata SuccessionDelay about 
    SingleWorkStationSystem::process::processNextItemWhileBufferNonEmpty::processNextItem::startTHENendProcessing {
  distribution = DistributionFunctionEL::UNIFORM;
  parameters = (5, 10);  // lower,upper bound
}

}