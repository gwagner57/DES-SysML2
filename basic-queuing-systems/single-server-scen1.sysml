package SingleServer_SimScenario1 {
  private import BasicQueuingSystems::*;

//--- The scenario to be executed -------------------------------
individual item def scenario :> SimScenario {
  attribute ::> description = "A simple workstation simulation scenario";
  attribute ::> timeModel = TimeModelEL::CONTINUOUS;
  attribute ::> timeUnit = "seconds";
  attribute ::> simTime = 3600;  // simulate for 1 hour
  // The system of interest (defined with an initial state)
  item redefines soi: SingleServerQueuingSystem {
    part ::> server := new Server(
        status = ServerStatusEL::AVAILABLE, queue = new Queue(length = 0));
  }
}

//--- Random Variables -------------------------------
metadata StartEventRecurrence about SingleServerQueuingSystem::server::arrival {
  distribution = DistributionFunctionEL::EXPONENTIAL;
  parameters = (0.125);  // event rate (lambda)
}
metadata ActvityDuration about 
    SingleServerQueuingSystem::server::processItemsWhileQueueNonEmpty::w::body::processItem {
  distribution = DistributionFunctionEL::UNIFORM;
  parameters = (5, 10);  // lower,upper bound
}

}