'''
 * (C) Copyright 04/2022 
 *
 * Anfatec Instruments AG 
 * Melanchthonstr. 28 
 * 08606 Oelsnitz/i.V.
 * Germany
 * https://www.anfatec.de/
 *
 * Feel free to use it.
 *
 
'''

# -*- coding: UTF-8 -*-
import sys
import time
import DLLfunc    #dll functions

DLLfunc.SetAmplitude(0.1)
time.sleep(1)

#Get Amplitude (Channel 2)
for i in range(0,26):
    R = DLLfunc.GetLockinChannel(2)
    print(i, '\t', R)
    time.sleep(4)
