# Anfatec USB Lock-In 250 Interface Notes

## Objective
Create a Python wrapper for the Anfatec USB Lock-In 250 so it can be used inside the MOKE control framework.

## Hardware
- Instrument: Anfatec USB Lock-In 250
- Connection: USB
- Working control machine: Windows XP 32-bit instrument PC

## Software stack
The supported Anfatec Python route is Windows-only:

```text
Python
  -> LockIn_IOCTL.py
  -> pywin32 / DeviceIoControl
  -> Anfatec Windows driver
  -> USB Lock-In
```

Direct PyUSB control on macOS was investigated but abandoned because the packet protocol is hidden inside the Windows driver.

## Python environment
Working setup on the XP machine:

- Python 3.4.4 32-bit
- pywin32-219.win32-py3.4.exe
- pyserial installed
- pyvisa installed

The vendor `LockIn_IOCTL.py` required small edits for Python 3.4 compatibility:

- Removed/commented `from typing import List`
- Removed type annotations such as `FilterCoeff6: List[...]`
- Replaced Python 3.10 `match/case` blocks with `if/elif/else`
- Commented out `matplotlib.pyplot` import because plotting is not required for basic control

## Important setup detail
The serial number in `LockIn_IOCTL.py` must match the registry entry.

Original:

```python
SerNr = '282489'
```

Working value found from the machine:

```python
SerNr = '280043'
```

The registry contains calibration/scaling values under the instrument serial number. If this is wrong, registry reads return `None` and initialization fails.

## Validated vendor API calls
The following were tested directly through `LockIn_IOCTL.LockIn()` and worked:

```python
lia = LockIn_IOCTL.LockIn()
lia.SetLockInFreq(1000)
lia.SetLockInAmpl(0.1)
lia.SetLockInPhase(0)
lia.SetLockInTimeConst(9)
lia.GetLockInChannel(11)  # X
lia.GetLockInChannel(10)  # Y
lia.GetLockInChannel(12)  # R
lia.GetLockInChannel(13)  # theta / phi
```

## Channel mapping
Current mapping from the vendor code:

| Quantity | Channel |
|---|---:|
| X | 11 |
| Y | 10 |
| R | 12 |
| theta / phi | 13 |

## Wrapper design
The project wrapper should expose:

```python
connect()
disconnect()
identify()
shutdown()
set_frequency(frequency_Hz)
get_frequency()
set_amplitude(amplitude_V)
get_amplitude()
set_phase(phase_deg)
get_phase()
set_time_constant_index(index)
get_time_constant()
get_time_constant_index()
set_sensitivity_index(index)
get_sensitivity_V()
set_reference_source(index)
get_reference_source()
read_V()
```

The simulated driver is already working. The real backend should call the vendor API through `self.device = LockIn_IOCTL.LockIn()`.

## Current status
Completed:

- Python can import modified `LockIn_IOCTL.py`
- pywin32 works
- Lock-in opens successfully
- Registry serial number issue fixed
- Frequency, amplitude, phase, time constant, and readout calls work

Remaining:

- Finalize the wrapper class
- Verify exact function name for sensitivity if used
- Add a simple test script for the wrapper
- Decide whether vendor files should be committed or kept local, depending on license/redistribution terms
