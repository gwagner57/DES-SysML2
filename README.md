# DES-SysML2
SysML v2 libraries for [Discrete Event Simulation (DES)](https://sim4edu.com/explain/what-is-discrete-event-simulation) modeling and SysML v2 example models.

## Libraries

### The DES Library

Currently, this library supports *Event-Based Simulation* as defined by [Event Graphs](https://sim4edu.com/explain/what-are-event-graphs).

Support for *Activity-Based Simulation* (or BPMN-style simulation) is forthcoming.

## Example Models

### 1 Elevator Systems

Elevators are socio-technical systems that react to events like human users pushing a floor button or arriving at a certain floor.

<dl>
  <dt>Model: <code>elevator1.sysml</code> / Scenario(s): <code>elevator1-scen1.sysml</code></dt>
  <dd>In this simple case of an elevator serving only transports from floor 1 to floor 2, its operation can be modeled 
    in the form of a <em>case-based process</em> model expressed as a composite action type definition <em>goUpAndDown</em>. In such a
    case, events and actions can be sequenced with the help of (possibly conditional) succession declarations.</dd>
</dl>


### 2 Basic Queuing Systems

Basic models of queuing systems do not explicitly model the "entities" (or *processing objects*) 
that fill the queues and move through the system. Instead, queues are simply represented by their length, 
and the focus is on the sequencing of events.

Since the operation of a queuing system involves interwined process cases, it cannot be described as a case-based process,
in the form of a composite action type definition, but has to be described as a *system process* in the context of the system. 
However, since a conditional succession is currently not supported in the context of a part (a SysML v2 language quirk), a 
succession declaration annotated by @SuccessionCondition is used instead.

<dl>
  <dt>Library: <code>basic-queuing-systems.sysml</code> / Scenario(s): <code>single-server-scen1.sysml</code></dt>
  <dd>This library package contains three generic queuing system models: (1) Single-Server Queuing System,
    (2) Tandem Server Queuing System, (3) Single-Queue Two-Server Queuing System.</dd>
</dl>

### 3 Processing Networks

Under construction

## References

[1] https://github.com/MJP-Sys/SysML4DES
