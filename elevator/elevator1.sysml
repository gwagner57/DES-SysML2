package Elevator1 {
  private import DES::*;

//=======================================================================
enum def CabinStatusEL { IDLE1; MOVINGUP; STOPPED2; MOVINGDOWN; }
// The types of events, in which the elevator cabin participates.
#instant occurrence def GoButtonPushed;  // When a passenger pushes the "go" button.
#instant occurrence def ArrivedAtFloor1;  // When the elevator arrives at floor 1.
#instant occurrence def ArrivedAtFloor2;  // When the elevator arrives at floor 2.
// The basic types of actions performed by the elevator cabin.
#instant action def MoveUp {
  in elevCab: ElevatorCabin;
  assign elevCab.cabinStatus := CabinStatusEL::MOVINGUP;
}
#instant action def MoveDown {
  in elevCab: ElevatorCabin;
  assign elevCab.cabinStatus := CabinStatusEL::MOVINGDOWN;
}
#instant action def Stop {
  in elevCab: ElevatorCabin;
  if elevCab.cabinStatus == CabinStatusEL::MOVINGUP {
    assign elevCab.cabinStatus := CabinStatusEL::STOPPED2; }
  else if elevCab.cabinStatus == CabinStatusEL::MOVINGDOWN {
    assign elevCab.cabinStatus := CabinStatusEL::IDLE1; }
}

part def ElevatorCabin {
  attribute cabinStatus: CabinStatusEL;
  // The operational process of the elevator cabin
  action goUpAndDown[*] {
    occurrence goButtonPushed[1]: GoButtonPushed;
    action moveUp[1] { in elevCab = this; }
    occurrence arrivedAtFloor2[1]: ArrivedAtFloor2;
    action stop[1] { in elevCab = this; }
    action moveDown[1] { in elevCab = this; }
    occurrence arrivedAtFloor1[1]: ArrivedAtFloor1;
    succession goButtonPushedTHENmoveUpIFIDLE1
      first goButtonPushed if cabinStatus == cabinStatus::IDLE1 then [1] moveUp;
    succession moveUpTHENarrivedAtFloor2 first [1] moveUp then [1] arrivedAtFloor2;
    succession arrivedAtFloor2THENstop first [1] arrivedAtFloor2 then [1] stop;
    succession stopTHENmoveDown first [1] stop then [1] moveDown;
    succession moveDownTHENarrivedAtFloor1 first [1] moveDown then [1] arrivedAtFloor1;
    succession arrivedAtFloor1THENstop first [1] arrivedAtFloor1 then [1] stop;
  }
}

}