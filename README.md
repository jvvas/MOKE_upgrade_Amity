# MOKE_upgrade_Amity

Python control software for a modular Magneto-Optical-Kerr Effect system.

## Instruments controlled

- Tektronix power supply for the electromagnet
- Custom electronics board for polarity switching using serial port
- Anfatec USB LockIn 250
- Red laser with a polarizer (uncontrolled)
- Analyzer (need to incorporate control)

# Development Roadmap

## Stage 1 – Automated MOKE Measurements

The objective of Stage 1 is to automate the existing MOKE measurement system while keeping the current hardware largely unchanged.

## Planned features

* Tektronix power supply control
* Electromagnet current control with safe ramping
* Emergency stop and controlled shutdown
* Anfatec USB LockIn 250 integration
* Automated hysteresis loop measurements
* Data logging (CSV + metadata)
* Basic plotting and analysis notebooks

## Outcome

* Reliable, repeatable automated MOKE measurements
* Modular Python drivers for each instrument
* Stable software foundation for future expansion

## Future Stages

* Spatial MOKE using a CMOS camera
* Motorized stages and optical alignment
* Closed-loop magnetic field control
* Temperature-dependent measurements
* Graphical user interface (GUI)
* Advanced measurement automation

## Development Setup

### Tektronix PWS4305

Communication uses PyVISA with the `pyvisa-py` backend.

**Dependencies**

```bash
brew install libusb
python3 -m pip install pyvisa pyvisa-py pyusb
```

**Test connection**

```python
import pyvisa

rm = pyvisa.ResourceManager("@py")
print(rm.list_resources())
```
### Anfatec USB LockIn 250

The lock-in is detected by macOS in System Profiler, but it does not appear as:
- a PyVISA resource
- a serial device under `/dev/cu.*`

Communication likely requires the Anfatec USB driver/API.

### Anfatec USB LockIn 250

The lock-in is detected as a vendor-specific USB device and can be accessed using PyUSB.

USB details:
- Vendor ID: `0x2697`
- Product ID: `0x2000`
- Bulk OUT: `0x02`
- Bulk IN: `0x86`, `0x84`
- No sentivity in this lockin, remove it from the code.
### Relay
High: 3.3 V and Low: 0 V
When positive, it is 0,0
Negative,
Blue is high 
Red is low 
