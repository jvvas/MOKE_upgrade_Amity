#calling libraries

from src.devices.tektronix_pws4305 import TektronixPWS4305
from src.devices.anafatec_usblockin250 import AnafatecLockIn250
from src.devices.current_reversal import CurrentReversal
import time
import json

#inputs

currentmax_A = 0.2
npoints = 100
nloops = 5
sample_name = "KD"
file_name = sample_name+"3.json"

#instrument addresses

resource = "USB0::1689::914::C011503::0::INSTR"

DLL_PATH = (
    r"C:\Program Files\National Instruments"
    r"\LabVIEW 2010\resource\cviVXDWrapper.dll"
)

#instrument assignment

psu= TektronixPWS4305(resource_name = resource, simulation = False)
lockin = AnafatecLockIn250(simulation =False)
reversal = CurrentReversal(DLL_PATH)


#instrument initialization
psu.connect()

lockin.connect()
reversal.connect()
reversal.initialize()

#data initialzation

data = []


def linspace(start, stop, num):
    if num == 1:
        return [start]

    step = float(stop-start)/(num -1)
    return[start+i*step for i in range(num)]



C = linspace(-0,currentmax_A, int(npoints/2))
B = linspace(currentmax_A,(-1)*currentmax_A, npoints)
for num in range(0,nloops):
    C = C+B+B[::-1]

#loop

#we need a status bar
# 1 of 5
#estimated time

try:

    psu.output_on()
    with open("KD_2.json", "w") as f:

        for value in C:
            I =value
            if value < 0:
                value = -1*value
                reversal.set_negative()
                time.sleep(2)
            else:
                reversal.set_positive()
                time.sleep(2)
            psu.set_current(value)
            output = lockin.read_V()
            f.write(str(I)+','+str(output['X_V'])+','+str(output['Y_V'])+','+str(output['R_V'])+','+str(output['theta_deg'])+'\n')

finally:

    f.close()
    #with open("KD_1.json", "w") as f:
     #   json.dump(data, f, indent = 4)
    reversal.disconnect()
    lockin.shutdown()
    psu.shutdown()
