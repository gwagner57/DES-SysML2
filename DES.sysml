library package <DES> DiscreteEventSimulation {
  private import Metaobjects::SemanticMetadata;
  private import Base::Anything;
  public import SequenceFunctions::*;
  public import ScalarValues::*;
  public import Occurrences::HappensJustBefore;

//--- Defining a (FIFO) buffer data structure ------------------

  item def Buffer {
    doc /* FIFO buffer 
           The property 'elements' will have to be redefined like so: 
           item inputBuffer : Buffer { :>> elements[*]: <SpecificElementType>; }
    */
    ref elements[0..*] : Anything default := ();

    calc isEmpty {
      return : Boolean[1] = elements == null;
    }
    action push {   
      in element : Anything[1];
      // push the value to the buffer
      assign elements := (elements, element);
    } 
    calc pop {
      // return the first item from the input buffer
      out element : Anything[0..1] = if isEmpty() ?  null else head( elements);
      // remove the first item from the input buffer
      assign elements := tail( elements);
      return : Anything = element;
    }
  }

//--- Defining a base type for instantaneous events ------------------

occurrence def InstantaneousEvent {
  occurrence redefines endShot = startShot;
  derived attribute <occTime> occurrenceTime: Real;  // Time::TimeInstantValue = Time::TimeOf( self);
}
occurrence instantaneousEvents[0..*]: InstantaneousEvent;
// user-defined keyword #instant
metadata def <instant> InstantaneousEventType :> SemanticMetadata {
  :>> baseType = instantaneousEvents meta SysML::Usage;
}

//--- Defining Input Random Variables as Annotations ------------------

metadata def StartEventRecurrence {
  // The time between two consecutive occurrences of an event type
  // is either fixed or follows a distribution
  attribute fixedRecurrence[0..1]: Real;  // ISQ::TimeValue ?
  attribute distribution[0..1]: DistributionFunctionEL;
  attribute parameters[*] ordered nonunique: Real;
}
metadata def SuccessionDelay {
  // The delay of a followup event is either fixed or follows a distribution
  attribute fixedDelay[0..1]: Real;  // ISQ::TimeValue ?
  attribute distribution[0..1]: DistributionFunctionEL;
  attribute parameters[*] ordered nonunique: Real;
}
metadata def SuccessionCondition {
  attribute condition: String;
}
metadata def ActvityDuration {
  // The duration of an activity is either fixed or follows a distribution
  attribute fixedDuration[0..1]: Real;  // ISQ::TimeValue ?
  attribute distribution[0..1]: DistributionFunctionEL;
  attribute parameters[*] ordered nonunique: Real;
}
enum def DistributionFunctionEL { UNIFORM; DISCRETEUNIFORM; TRIANGULAR; 
  NORMAL; EXPONENTIAL; }

//--- Simulation Scenarios -------------------------------------

item def <SimScenario> SimulationScenario {
  attribute description[0..1]: String;
  attribute timeModel: TimeModelEL;
  attribute timeUnit[0..1]: String;
  item <soi> systemOfInterest: Parts::Part;
  // The simulation duration is given by an end time or a number of start events
  attribute <simTime> durationInSimTime[0..1]: Real;
  attribute <nmrOfStartEvents> durationInNmrOfStartEvents[0..1]: Natural;
  attribute executionMode: ExecutionModeEL default ExecutionModeEL::SINGLE_RUN;
  attribute nmrOfReplications[0..1]: Natural;
}
enum def TimeModelEL { DISCRETE; CONTINUOUS; }
enum def ExecutionModeEL { SINGLE_RUN; SIMPLE_EXPERIMENT; PARAMETER_VARIATION_EXPERIMENT; }

//-----------------------------------------------------------------------------------------
//--- Activity-Based Simulation -----------------------------------------------------------
//-----------------------------------------------------------------------------------------

enum def ResourceStatusEL { AVAILABLE; BUSY; OUT_OF_ORDER; }
item def Resource {
  attribute status: ResourceStatusEL;
}
item resources[*] : Resource;
metadata def <resource> ResourceProperty :> SemanticMetadata {
  :>> baseType = resources meta SysML::Usage;
}


//part def OperationalEnvironment {
//    doc /*
//         * Includes the system actors, the system of interest, and the 
//         * interaction events involving the actors and the system.
//         * Inspired by SystemContext concept of the MBSE methodology SYSMOD.
//         */
//    item actors[*];
//    part systemOfInterest;
//    occurrence userInteractionEvents[*]: InstantaneousEvent;
//}


}