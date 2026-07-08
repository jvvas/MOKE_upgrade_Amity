import pyvisa
import time

class TektronixPWS4305:
    def __init__(self, resource_name = None, simulation = False):
        self.resource_name = resource_name
        self.simulation = simulation
        self.connected = False
        self.rm = None
        self.instrument = None
        
        voltage_limit_V = 5.0
        self.voltage_limit_V = voltage_limit_V
        max_voltage_V = 30.0
        self.max_voltage_V = max_voltage_V
        
        self.current_setpoint_A = 0.0
        max_current_A = 5.0
        self.max_current_A = max_current_A

    def connect(self):
        if self.simulation:
            self.connected = True
            print("Connected to simulated Tektronix PWS4305")
            return
        rm = pyvisa.ResourceManager()
        resources = rm.list_resources()

        if len(resources) == 0:
            raise RuntimeError("No VISA instruments found. Check USB cable, power and VISA drivers")
        
        print("Available VISA resources:")
        print(resources)

        ## need to connect to the device based on the options available and set the voltage limits and set current to 0

    def identify(self):
        if self.simulation:
            return "TEKTRONIX, PWS4305, SIMULATED"
        self._check_connected()

        return self.instrument.query("*IDN?").strip()

    def _check_connected(self):
        if not self.connected:
            raise RuntimeError("Power supply is not connected") 

    def output_on(self):
        self._check_connected()

        if self.simulation:
            print("Simulated output ON")
            return

        self.instrument.write("OUTP ON")

    def output_off(self):
        self._check_connected()

        if self.simulation:
            print("Simulated output OFF")
            return

        self.instrument.write("OUTP OFF")

    def set_voltage_limit(self, voltage_V):
        self._check_connected()

        if voltage_V> self.max_voltage_V:
            raise ValueError(f"Voltage exceeds max_voltage_V = {self.max_voltage_V}V")

        if voltage_V < 0:
            
            raise ValueError("Voltage limit must be positive")

        if self.simulation:
            self.voltage_limit_V = voltage_V
            print(f"Voltage limit set to {self.voltage_limit_V} V")  
        return

        self.instrument.write(f"VOLT {voltage_V}")

    def set_current(self, current_A):
        self._check_connected()

        if current_A < 0:
            raise ValueError("Current must be positive. Polarity will be handled separately")
        if current_A > self.max_current_A:
            raise ValueError(f"Current exceeds max_current = {self.max_current_A} A")
                             
        self.current_setpoint_A = current_A

        if self.simulation:
            print(f"Current setpoint set to {self.current_setpoint_A} A")
        return

        self.instrument.write(f"CURR {current_A}")

    def get_current(self):
        return self.current_setpoint_A

    def get_voltage_limit(self):
        return self.voltage_limit_V

    def measure_current(self):
        self._check_connected()

        if self.simulation:
            return self.current_setpoint_A

        response = self.instrument.query("MEAS:CURR?")
        return float(response)

    def measure_voltage(self):
        self._check_connected()

        if self.simulation:
            return self.voltage_limit_V

        response = self.instrument.query("MEAS:VOLT?")
        return float(response)

    def disconnect(self):        
        if not self.connected:
            print("Power supply is already disconnected")
            return
            
        self.output_off()
        if self.simulation:
            self.connected = False
            print("Disconnected from simulated Tektronix PWS4305")
            return

        self.instrument.close()
        self.rm.close()

        self.instrument = None
        self.rm = None
        self.connected = False
        print("Disconnected")

    def ramp_current(self, target_current_A, step_A = 0.01, delay_s = 0.2):
        self._check_connected()

        if target_current_A < 0:
            raise ValueError("Targer current must be positive.")

        start_current_A = self.current_setpoint_A

        diff = target_current_A- start_current_A
        direction = 1 if diff > 0 else -1
        

        if abs(diff) < 1e-9:
            return
            
        
        current_A = start_current_A
        while abs(current_A - target_current_A) > 1e-9:
            current_A += direction*step_A
            
            if direction * (target_current_A - current_A)< 0:
                current_A =  target_current_A
            self.set_current(current_A)
            time.sleep(delay_s)

    def emergency_stop(self):
        self._check_connected()

        try:
            self.set_current(0.0)
        finally:
            self.output_off()

        print("Emergency stop executed")

    def shutdown(self):
        self._check_connected()

        self.ramp_current(0.0)
        self.output_off()
        self.disconnect()

        print("Power supply shut down")
        
    
            
                               
        