package BasicQueuingSystems {
  doc /* --------------------------------------------------------------------------
       Basic models of queuing systems do not explicitly model the "entities" (or 
       processing objects) that fill the queues and move through the system. Instead, 
       queues are simply represented by their length, and the focus is on the 
       sequencing of events.
    */
  public import DES::*;

/* ------------------------------------------------------------------------------ 
   The components of basic queuing systems in the form of object and event types.
   ------------------------------------------------------------------------------*/
enum def ServerStatusEL { AVAILABLE; BUSY; }
// The object types of the model
part def Queue {
  attribute length: Integer;
}
part def Server {
  attribute status: ServerStatusEL;
  ref queue: Queue;
}
// The event types of the model
#instant occurrence def ArrivalAtQueue {
  ref q: Queue;
  action onEvent {
    assign q.length := q.length + 1;
  }
}
#instant occurrence def ArrivalAtServer {
  ref s: Server;
  action onEvent {
    assign s.queue.length := s.queue.length + 1;
  }
}
#instant occurrence def ProcessingStart {
  ref s: Server  ;
  action onEvent { 
    if s.status == ServerStatusEL::AVAILABLE {assign s.status := ServerStatusEL::BUSY;}
  }
}
#instant occurrence def ProcessingEnd {
  ref s: Server;
  action onEvent {
    if s.queue.length == 0 { assign s.status := ServerStatusEL::AVAILABLE; }
    else { assign s.queue.length := s.queue.length - 1; }
  }
}
#instant occurrence def Departure;
action def ProcessItem {
  ref s: Server;
  occurrence startProcessing[1]: ProcessingStart { ::> s = ProcessItem::s; }
  occurrence endProcessing[1]: ProcessingEnd { ::> s = ProcessItem::s; }
  succession startTHENendProcessing
    first [1] startProcessing then [1] endProcessing;
}
/* ------------------------------------------------------------------------- */
part def SingleServerQueuingSystem {
doc /* ---------------------------------------------------------------------
       A single server queuing system consists of one queue-server combination.
    */
  part server: Server {
    occurrence arrival[*]: ArrivalAtServer { ::> s = server; }
    occurrence depart[*]: Departure;
    action processItemsWhileQueueNonEmpty { 
      action w while server.queue.length > 0 {
        action processItem: ProcessItem { ::> s = server; }
        succession processItemTHENdepart:HappensJustBefore 
          first [1] processItem then [1] depart;
      }
    }
    succession arrivalTHENprocessItemsIFserverAvailable:HappensJustBefore 
      first arrival then [0..1] processItemsWhileQueueNonEmpty {
        @SuccessionCondition { 
          condition = "server.status == ServerStatusEL::AVAILABLE"; }
    }
    doc /* The following succession declaration would be the desirable way of 
           expressing the conditional sequencing of arrival events and 
           processItemsWhileQueueNonEmpty activities, but such a conditional 
           succession in the context of a part is currently not supported by 
           SysML v2. Therefore, the above annotated succession declaration is 
           used instead.

    succession arrivalTHENprocessItemsIFserverAvailable:HappensJustBefore 
      first arrival if server.status == ServerStatusEL::AVAILABLE 
      then [1] processItemsWhileQueueNonEmpty;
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
  part server1: Server {
    occurrence arrival[*]: ArrivalAtServer { ::> s = server1; }
    action processItemsWhileQueueNonEmpty { 
      while server1.queue.length > 0 {
        action processItem: ProcessItem { ::> s = server1; }
        succession processItemTHENarrivalAt2[1]:HappensJustBefore 
          first [1] processItem then [1] server2.arrival;
      }
    }
    succession arrivalTHENprocessItemsIFserverAvailable:HappensJustBefore 
      first arrival then [0..1] processItemsWhileQueueNonEmpty {
        @SuccessionCondition { 
          condition = "server1.status == ServerStatusEL::AVAILABLE"; }
    }
  }
  part server2: Server {
    occurrence arrival[*]: ArrivalAtServer { ::> s = server2; }
    occurrence depart[*]: Departure;
    action processItemsWhileQueueNonEmpty { 
      while server2.queue.length > 0 {
        action processItem: ProcessItem { ::> s = server2; }
        succession processItemTHENdepart[1]:HappensJustBefore 
          first [1] processItem then [1] depart;
      }
    }
    succession arrivalTHENprocessItemsIFserverAvailable:HappensJustBefore 
      first arrival then [0..1] processItemsWhileQueueNonEmpty {
        @SuccessionCondition { 
          condition = "server2.status == ServerStatusEL::AVAILABLE"; }
    }
  }
}
/* ------------------------------------------------------------------------- */
part def SingleQueueTwoServerQueuingSystem {  
doc /* ---------------------------------------------------------------------
       A single-queue two-server queuing system consists of a queue and two 
       servers sharing that queue.
    */
  part queue: Queue;
  occurrence arrival[*]: ArrivalAtQueue;
  occurrence depart[*]: Departure;
  part server1: Server {
    // bind the server queue to the system queue
    redefines queue = SingleQueueTwoServerQueuingSystem::queue;
    action processItemsWhileQueueNonEmpty { 
      while server1.queue.length > 0 {
        action processItem: ProcessItem { ::> s = server1; }
        succession processItemTHENdepart[1] first [1] processItem then [1] depart;
      }
    }
  }
  part server2: Server {
    // bind the server queue to the system queue
    redefines queue = SingleQueueTwoServerQueuingSystem::queue;
    action processItemsWhileQueueNonEmpty { 
      while server2.queue.length > 0 {
        action processItem: ProcessItem { ::> s = server2; }
        succession processItemTHENdepart[1] first [1] processItem then [1] depart;
      }
    }
  }
  doc /* How to properly sequence the arrival events and the processItems actions 
         of the two servers is not yet clear. The following succession declarations 
         are a first attempt to express the desired sequencing, but they are not 
         yet correct.
    */
  succession arrivalTHENprocessItemsAtServer1IFavailable:HappensJustBefore 
    first arrival then [0..1] server1.processItemsWhileQueueNonEmpty {
      @SuccessionCondition { 
        condition = "server1.status == ServerStatusEL::AVAILABLE"; }
  }
  succession arrivalTHENprocessItemsAtServer2IFavailable:HappensJustBefore 
    first arrival then [0..1] server2.processItemsWhileQueueNonEmpty {
      @SuccessionCondition { 
        condition = "server2.status == ServerStatusEL::AVAILABLE"; }
  }
}

}