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
import DLLfunc    #dll functions

# Output X, Y, R, Phi, no. of version

for i in range(0, 4):
    value=DLLfunc.GetLockinChannel(i);
    print(value)
print('');
version=DLLfunc.GetVersion()
print(version)

