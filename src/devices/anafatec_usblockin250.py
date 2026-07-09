try:
    from . import LockIn_IOCTL 
except ImportError:
    LockIn_IOCTL = None
    
class AnafatecLockIn250:
    def __init__(self, simulation= True):
        self.simulation = simulation
        self.connected = False
        self.device = None

        self.frequency_Hz = 100.0
        self.amplitude_V = 1.0
        self.phase_deg = 0.0

        #time constants
        self.time_constant_index = 0
        self.allowed_time_constants_s = [
            10e-6, 20e-6, 50e-6, 
            100e-6, 200e-6, 500e-6,
            1e-3, 2e-3, 5e-3,
            10e-3, 20e-3, 50e-3, 
            100e-3, 200e-3, 500e-3,
            1.0, 2.0, 5.0
        ]
        self.time_constant_s = self.allowed_time_constants_s[self.time_constant_index]

        #sensitivity part
        self.allowed_sensitivities_V = [
            10e-9, 20e-9, 50e-9,
            100e-9, 200e-9, 500e-9,
            1e-6, 2e-6, 5e-6,
            10e-6, 20e-6, 50e-6,
            100e-6, 200e-6, 500e-6,
            1e-3, 2e-3, 5e-3,
            10e-3, 20e-3, 50e-3,
            100e-3, 200e-3, 500e-3,
            1, 2, 5,
            10
        ]
        self.sensitivity_index = len(self.allowed_sensitivities_V)-1
        self.sensitivity_V = self.allowed_sensitivities_V[self.sensitivity_index]

        #reference source

        self.allowed_reference_sources = ["internal", "external"]
        self.reference_source_index = 0
        self.reference_source = self.allowed_reference_sources[self.reference_source_index]
                
            
            

## Basic connection disconnection features first

    def connect(self):
        if self.simulation:
            self.connected = True
            self.device = "Simulated LockIn"
            print("Connected to simulated Anfatec USB LockIn 250")
            return
            
        if LockIn_IOCTL is None:
                raise RuntimeError(
                    "LockIn_IOCTL could not be imported This requires windows and drivers from Anafatec".
                        )

        ##connects to the device
        
        self.device = LockIn_IOCTL.LockIn()
        self.connected = True

        ##initializes the devices to initial settings

        self.set_frequency(self.frequency_Hz)
        self.set_amplitude(self.amplitude_V)
        self.set_phase(self.phase_deg)
        self.set_sensitivity_index(self.sensitivity_index)
        self.set_reference_source(self.reference_source_index)
        self.set_time_constant_index(self.time_constant_index)


    def disconnect(self):
        if not self.connected:
            print("Lock-in already disconnected")
            return

        self.connected = False
        self.device = None
            

        print("Anfatec USB LockIn 250 disconnected")
        #TODO: Disconnect real device

    def _check_connected(self):
        if not self.connected:
            raise RuntimeError("Lock-in not connected")

    def identify(self):
        self._check_connected()
        if self.simulation:
            return "Anafetec USB LockIn 250 :Simulated"

        return "Anafatec USB LockIn 250"

        # TODO: Query the real device
        #self._check_connected()

    def shutdown(self):
        self._check_connected()
        self.disconnect()


## set/get parameters

    def set_frequency(self, frequency_Hz):
        self._check_connected()
        if frequency_Hz < 10e-3 or frequency_Hz > 250e3:
            raise ValueError("Frequency out of range (10 mHz to 250 kHz). Please enter frequency in this range")
        self.frequency_Hz = frequency_Hz
        
        if self.simulation:
            print(f"Frequency set to {self.frequency_Hz} Hz")
            return

        self.device.SetLockInFreq(self.frequency_Hz)

        print(f"Frequency set to {self.frequency_Hz} Hz")

        #TODO passing the frequency to the actual device

    def get_frequency(self):
        self._check_connected()
        return self.frequency_Hz


    def set_amplitude(self, amplitude_V):
        self._check_connected()
        if amplitude_V< 0.1e-3 or amplitude_V>7:
            raise ValueError("Amplitude out of range, set between 0.1 mV to 7 V")
        self.amplitude_V = amplitude_V

        if self.simulation:
            print(f"Amplitude set to {self.amplitude_V} V")
            return

        #TODO: actual device pass
        self.device.SetLockInAmpl(self.amplitude_V)

        print(f"Amplitude set to {self.amplitude_V} V")

    def get_amplitude(self):
        self._check_connected()
        return self.amplitude_V

    def set_phase(self, phase_deg):
        self._check_connected()

        phase_deg = phase_deg % 360

        self.phase_deg = phase_deg

        if self.simulation:
            print(f"Phase has been set to {self.phase_deg} deg")
            return

        
        self.device.SetLockInPhase(self.phase_deg)

        print(f"Phase set to {self.phase_deg} deg")
        

    def get_phase(self):
        self._check_connected()
        return self.phase_deg

    def set_time_constant_index(self, time_constant_index):
        self._check_connected()

        if time_constant_index < 0 or time_constant_index >= len(self.allowed_time_constants_s):
            raise ValueError(f"Time constant out of range"
                             f"Time constant index need to be between 0 and {len(self.allowed_time_constants_s)-1}."
                             f"Please use function get_allowed_time_constants_s() for more information "
                            )
        
        self.time_constant_index = time_constant_index
        self.time_constant_s = self.allowed_time_constants_s[self.time_constant_index]

        if self.simulation:
            print(f"Time constant has been set to {self.time_constant_s} s")
            return

        #TODO: Actual device setting
        self.device.SetLockInTimeConst(self.time_constant_index)
        print(f"Time constant set to {self.time_constant_s} s")

    def get_time_constant(self):
        self._check_connected()
        return self.time_constant_s

    def get_time_constant_index(self):
        self._check_connected()
        return self.time_constant_index

    def get_allowed_time_constants_s(self):
        for index, value in enumerate(self.allowed_time_constants_s):
            print(f"{index}:{value}")


    def set_sensitivity_index(self,sensitivity_index):
        self._check_connected()

        if sensitivity_index<0 or sensitivity_index>= len(self.allowed_sensitivities_V):
            raise ValueError(
                f"Sensitivity index out of range."
                f"The index must be between 0 and {len(self.allowed_sensitivities_V)-1}."
                f"Please check function get_allowed_sensitivities_V() for more information"
            )

        self.sensitivity_index = sensitivity_index
        self.sensitivity_V = self.allowed_sensitivities_V[self.sensitivity_index]

        if self.simulation:
            print(f"Sensitivity has been set to {self.sensitivity_V} V")
            return

        #TODO: Actual device part
        self.device.SetLockInSensitivity(self.sensitivity_index)
        print(f"Sensitivity set to {self.sensitivity_V} V")

    def get_sensitivity_V(self):
        self._check_connected()
        return self.sensitivity_V

    def get_sensitivity_index(self):
        self._check_connected()
        return self.sensitivity_index
        
    def get_allowed_sensitivities_V(self):
        for index, value in enumerate(self.allowed_sensitivities_V):
            print(f"{index}: {value}")


    #reference sources

    def set_reference_source(self, reference_source_index):
        self._check_connected()
        if reference_source_index not in (0,1):
            raise ValueError("Enter 0 for internal and 1 for external")

        self.reference_source = self.allowed_reference_sources[reference_source_index]
        self.reference_source_index = reference_source_index

        if self.simulation:
            print(f"The reference source is {self.reference_source}")
            return

        self.device.SetLockInPllOn(self.reference_source_index)
        print(f"Reference set to {self.reference_source}")
                  

    def get_reference_source(self): 
        self._check_connected()
        return self.reference_source

    def get_reference_source_index(self):
        self._check_connected()
        return self.reference_source_index

    def get_allowed_reference_sources(self):
        for index, value in enumerate(self.allowed_reference_sources):
            print(f"{index}: {value}")


    def read_V(self):
        self._check_connected()
        if self.simulation:
            return {
                "X_V": 0.0,
                "Y_V": 0.0,
                "R_V": 0.0,
                "theta_deg": 0.0,
            }

       return {
           "X_V": self.device.GetLockInChannel(11),
           "Y_V": self.device.GetLockInChannel(10),
           "R_V": self.device.GetLockInChannel(12),
           "theta_deg": self.device.GetLockInChannel(13),
       }
                
            
        
        

        
        
    
        
 

    