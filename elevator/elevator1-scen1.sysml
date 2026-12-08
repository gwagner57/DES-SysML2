package Elevator1_SimScenario1 {
  private import DES::*;
  private import Elevator1::*;

//--- The scenario to be executed -------------------------------
individual item def scenario :> SimScenario {
  attribute ::> description = "A simple elevator simulation scenario";
  attribute ::> timeModel = TimeModelEL::CONTINUOUS;
  attribute ::> timeUnit = "seconds";
  attribute ::> simTime = 3600;  // simulate for 1 hour
  // The system of interest (defined with an initial state)
  item redefines soi: ElevatorCabin {
    attribute ::> cabinStatus := CabinStatusEL::IDLE1;
  }
}

//--- Random Variables -------------------------------
metadata StartEventRecurrence about GoButtonPushed {
  distribution = DistributionFunctionEL::EXPONENTIAL;
  parameters = (1);  // event rate (lambda)
}
metadata SuccessionDelay about ElevatorCabin::goUpAndDown::moveUpTHENarrivedAtFloor2 {
  distribution = DistributionFunctionEL::UNIFORM;
  parameters = (5, 10);  // lower/upper bound
}
metadata SuccessionDelay about ElevatorCabin::goUpAndDown::stopTHENmoveDown {
  distribution = DistributionFunctionEL::UNIFORM;
  parameters = (5, 10);  // lower/upper bound
}
metadata SuccessionDelay about ElevatorCabin::goUpAndDown::moveDownTHENarrivedAtFloor1 {
  distribution = DistributionFunctionEL::UNIFORM;
  parameters = (5, 10);  // lower/upper bound
}

}