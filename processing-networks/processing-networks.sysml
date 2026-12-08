package ProcessingNetworks {
  private import SequenceFunctions::*;
  private import DES::*;

/* ------------------------------------------------------------------------ 
   The components of queuing systems in the form of object and event types.
   ------------------------------------------------------------------------*/
enum def WorkStationStatusEL { AVAILABLE; BUSY; }
// The object types of the model
item def WorkItem {
  attribute itemNo: Natural;
}
part def WorkStation {
  attribute status: WorkStationStatusEL;
  item workItems: Buffer { // FIFO queue
    :>> elements[*]: WorkItem;
  }
  item workItemInProcess: WorkItem;
  item workItemToDepart: WorkItem;
}
// The types of events, in which a workstation participates
#instevt def Arrival {
  ref wi = new WorkItem();
  ref ws: WorkStation;
  action onEvent {
    perform ws.workItems.push{ in value = wi;}
  }
}
#instevt def ProcessingStart {
  ref ws: WorkStation;
  action onEvent { 
    assign ws.workItemInProcess := (ws.workItems.pop() as WorkItem);
    if ws.status == WorkStationStatusEL::AVAILABLE {
      assign ws.status := WorkStationStatusEL::BUSY;
    }
  }
}
#instevt def ProcessingEnd {
  ref ws: WorkStation;
  action onEvent {
    assign ws.workItemToDepart := ws.workItemInProcess;
    assign ws.workItemInProcess := null;
    if ws.workItems.isEmpty() { assign ws.status := WorkStationStatusEL::AVAILABLE; }
  }
}
#instevt def Departure {
  ref ws: WorkStation;
  action onEvent {
    assign ws.workItemToDepart := null;}
}
action def ProcessItem {
  ref ws: WorkStation;
  #instevt startProcessing[1]: ProcessingStart { ::> ws = ProcessItem::ws; }
  #instevt endProcessing[1]: ProcessingEnd { ::> ws = ProcessItem::ws; }
  succession startTHENendProcessing[1] 
    first [1] startProcessing then [1] endProcessing;
}
/* ------------------------------------------------------------------------- */
part def SingleServerQueuingSystem {
doc /* ---------------------------------------------------------------------
       A single server queuing system consists of one queue-server combination.
    */
  part workStation: WorkStation {
    #instevt arrival[*]: Arrival { ::> ws = workStation; }
    #instevt depart[*]: Departure { ::> ws = workStation; }
    action processItemsWhileBufferNonEmpty { 
      while not workStation.workItems.isEmpty {
        action processItem: ProcessItem { ::> ws = workStation; }
        succession processItemTHENdepart[1] first [1] processItem then [1] depart;
      }
    }
    succession arrivalTHENprocessItemsIFwsAvailable:HappensJustBefore 
      first arrival then [1] processItemsWhileBufferNonEmpty {
        @SuccessionCondition { 
          condition = "workStation.status == WorkStationStatusEL::AVAILABLE"; }
    }
    doc /* The following succession declaration would be the desirable way of 
           expressing the conditional sequencing of arrival events and 
           processItemsWhileBufferNonEmpty activities, but such a conditional 
           succession in the context of a part is currently not supported by 
           SysML v2. Therefore, the above annotated succession declaration is 
           used instead.

    succession arrivalTHENprocessItemsIFwsAvailable:HappensJustBefore 
      first arrival if workStation.status == WorkStationStatusEL::AVAILABLE 
      then [1] processItemsWhileBufferNonEmpty;
    */
  }
}
/* ------------------------------------------------------------------------- */
part def TandemServerQueuingSystem {
doc /* ---------------------------------------------------------------------
       A tandem server queuing system consists of two queue-server combinations 
       in series, where the output of the first server is the input to the 
       second server.
    */
  part workStation1: WorkStation {
    #instevt arrival[*]: Arrival { ::> ws = workStation1; }
    action processItemsWhileBufferNonEmpty { 
      while not workStation1.workItems.isEmpty {
        action processItem: ProcessItem { ::> ws = workStation1; }
        succession processItemTHENarrivalAt2[1]:HappensJustBefore 
          first [1] processItem then [1] workStation2.arrival;
      }
    }
  }
  part workStation2: WorkStation {
    #instevt arrival[*]: Arrival { ::> ws = workStation2; }
    #instevt depart[*]: Departure { ::> ws = workStation2; }
    action processItemsWhileBufferNonEmpty { 
      while not workStation2.workItems.isEmpty {
        action processItem: ProcessItem { ::> ws = workStation2; }
        succession processItemTHENdepart[1]:HappensJustBefore 
          first [1] processItem then [1] depart;
      }
    }
  }
}
/* ------------------------------------------------------------------------- */
part def SingleQueueTwoServerQueuingSystem {  
/* ------------------------------------------------------------------------- */
  part workStation1: WorkStation {
    #instevt arrival[*]: Arrival { ::> ws = workStation1; }
    action processItemsWhileBufferNonEmpty { 
      while not workStation1.workItems.isEmpty {
        action processItem: ProcessItem { ::> ws = workStation1; }
        succession processItemTHENdepart[1] 
          first [1] processItem then [1] workStation2.arrival;
      }
    }
  }
  part workStation2: WorkStation {
    #instevt arrival[*]: Arrival { ::> ws = workStation2; }
    #instevt depart[*]: Departure { ::> ws = workStation2; }
    action processItemsWhileBufferNonEmpty { 
      while not workStation2.workItems.isEmpty {
        action processItem: ProcessItem { ::> ws = workStation2; }
        succession processItemTHENdepart[1] first [1] processItem then [1] depart;
      }
    }
  }
}

}