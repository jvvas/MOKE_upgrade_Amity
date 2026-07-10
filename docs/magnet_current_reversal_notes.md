# Magnet Current Reversal Interface Notes

Date: 10 July 2026

## Objective

Document what was learned while reverse engineering the legacy LabVIEW-controlled magnet current reversal interface, so that it can later be replaced by a Python driver in the MOKE control framework.

## Hardware Interface

The magnet current reversal electronics is connected to the control PC through a DB-25 parallel/printer port.

Observed hardware facts:

- The connector is a DB-25 style parallel-port connector.
- The cable goes to the PC parallel port.
- Only three wires leave the DB-25 connector and go to the current reversal electronics.
- The likely interpretation is:
  - one ground line,
  - two digital signal lines.

This suggests that the current reversal electronics is not using the full 8-bit parallel data bus. It is most likely using two digital output lines plus ground.

## Legacy Software Path

The current LabVIEW control path is:

```text
LabVIEW
  -> Out Port32.vi
  -> cviVXDWrapper.dll
  -> NI low-level I/O driver
  -> PC parallel port
  -> current reversal electronics
```

## NI Driver / DLL

The relevant DLL is:

```text
cviVXDWrapper.dll
```

Python was able to load this DLL using:

```python
import ctypes

dll = ctypes.WinDLL(r"C:\Program Files\National Instruments\LabVIEW 2010\resource\cviVXDWrapper.dll")
```

The NI low-level support driver was checked using:

```python
dll.CVILowLevelSupportDriverLoaded()
```

The returned value was:

```text
1
```

Meaning: the NI low-level support driver is installed and loaded.

## LabVIEW Function Used for Port Write

Inspection of `Out Port32.vi` showed that the actual write operation uses:

```text
CVI_outpd
```

from:

```text
cviVXDWrapper.dll
```

The `True` case in the LabVIEW VI corresponds to the error path for when the driver is not loaded. The `False` case contains the actual port write.

## Expected Python Call

The corresponding Python call is expected to be:

```python
import ctypes

dll = ctypes.WinDLL(r"FULL_PATH_TO_cviVXDWrapper.dll")

# Function signature inferred from LabVIEW Out Port32.vi usage
dll.CVI_outpd.argtypes = [ctypes.c_uint16, ctypes.c_uint32]
dll.CVI_outpd.restype = None

# Example writes
dll.CVI_outpd(0x378, 0)  # all low
dll.CVI_outpd(0x378, 1)  # state 1
dll.CVI_outpd(0x378, 2)  # state 2
dll.CVI_outpd(0x378, 3)  # state 3
```

## Parallel Port Addressing

For a standard LPT1 parallel port:

```text
Base address = 0x378
```

The standard data pins are:

| Data bit | DB-25 pin | Decimal value |
|---------:|----------:|--------------:|
| D0 | Pin 2 | 1 |
| D1 | Pin 3 | 2 |
| D2 | Pin 4 | 4 |
| D3 | Pin 5 | 8 |
| D4 | Pin 6 | 16 |
| D5 | Pin 7 | 32 |
| D6 | Pin 8 | 64 |
| D7 | Pin 9 | 128 |

Because only two signal wires are connected, only four software states are expected to matter:

| Output value | Binary state | Meaning |
|-------------:|--------------|---------|
| 0 | 00 | To be measured |
| 1 | 01 | To be measured |
| 2 | 10 | To be measured |
| 3 | 11 | To be measured |

## Pending Electrical Verification

To be done with a multimeter:

1. Identify the three wires from the DB-25 connector:
   - green wire -> DB-25 pin number,
   - white wire -> DB-25 pin number,
   - black wire -> DB-25 pin number.

2. Confirm which wire is ground.

3. Measure signal voltages for each software output state:

| Output value | Signal wire 1 voltage | Signal wire 2 voltage | Observed hardware state |
|-------------:|-----------------------|-----------------------|--------------------------|
| 0 | | | |
| 1 | | | |
| 2 | | | |
| 3 | | | |

4. Map output states to magnet current reversal states:

| Output value | Magnet state |
|-------------:|--------------|
| 0 | To be determined |
| 1 | To be determined |
| 2 | To be determined |
| 3 | To be determined |

## Planned Python Driver

A simple Python class will be built around `CVI_outpd()`.

Planned class name:

```python
ParallelPortToggle
```

Planned methods:

```python
connect()
write(value)
off()
line1_on()
line2_on()
both_on()
disconnect()
```

Later, after electrical verification, a higher-level magnet control class can expose:

```python
set_positive()
set_negative()
off()
```

## Current Status

Completed:

- Python 3.4 installed on the XP instrument-control PC.
- pywin32 installed and working.
- Anfatec USB lock-in Python interface works after correcting the serial number.
- NI low-level I/O driver confirmed loaded.
- `cviVXDWrapper.dll` loads from Python.
- LabVIEW write function identified as `CVI_outpd`.

Remaining:

- Measure physical DB-25 wire mapping.
- Measure the two signal lines for values 0, 1, 2, and 3.
- Determine which software value corresponds to forward, reverse, and off.
- Implement final Python driver class.
