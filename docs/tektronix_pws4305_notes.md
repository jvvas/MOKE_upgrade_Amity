# Tektronix PWS4305 Power Supply Interface Notes

## Objective
Create a Python driver for the Tektronix PWS4305 power supply for use in the MOKE control framework.

## Hardware
- Instrument: Tektronix PWS4305
- Function: Programmable DC power supply
- Intended role: Magnet/electronics power control in the MOKE setup

## Driver structure
The driver should follow the same pattern used for other instruments:

```python
__init__()
connect()
disconnect()
_check_connected()
identify()
shutdown()
```

Then add controlled setters/getters for actual use cases.

## Current driver fields
The initial driver design included:

```python
self.resource_name
self.simulation
self.connected
self.rm
self.instrument
self.voltage_limit_V
self.max_voltage_V
self.current_setpoint_A
self.max_current_A
```

## Safety limits
Initial safe/default limits discussed:

```python
voltage_limit_V = 5.0
max_voltage_V = 30.0
max_current_A = 5.0
```

The lower `voltage_limit_V` is intended as a software safety limit. `max_voltage_V` and `max_current_A` represent instrument capability limits.

## Connection issue found earlier
A previous error occurred:

```text
TypeError: TektronixPWS4305.connect() takes 1 positional argument but 2 were given
```

This means the driver API and how it was called were inconsistent. The likely fix is to either:

1. pass the resource name during object creation, then call `connect()` with no arguments, or
2. allow `connect(resource_name)` explicitly.

Preferred style for consistency:

```python
psu = TektronixPWS4305(resource_name="...")
psu.connect()
```

## Expected implementation route
Unlike the Anfatec lock-in, the Tektronix supply is expected to be controlled using VISA/SCPI.

Likely software stack:

```text
Python
  -> pyvisa
  -> VISA backend / USBTMC
  -> Tektronix PWS4305
```

## Suggested core methods
Minimum useful control methods:

```python
set_voltage(voltage_V)
get_voltage()
set_current(current_A)
get_current()
output_on()
output_off()
get_output_state()
measure_voltage()
measure_current()
```

## Safety behavior
Before writing any setpoint to hardware:

- check that the device is connected
- validate voltage against `voltage_limit_V`
- validate current against `max_current_A`
- avoid enabling output automatically during connection

## Current status
Completed / known:

- Basic class design started
- USB address/resource was found previously
- Simulation-style structure was discussed

Remaining:

- Re-check VISA resource detection on the actual machine
- Finalize `connect()` behavior
- Verify `identify()` with `*IDN?`
- Implement voltage/current/output commands
- Test using small safe setpoints before connecting to real loads
