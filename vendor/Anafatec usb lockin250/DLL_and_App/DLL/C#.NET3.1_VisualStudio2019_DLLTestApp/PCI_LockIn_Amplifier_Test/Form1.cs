// Copyright (C) 2022 Manuela Schneider

// mailbox@anfatec.de
// Anfatec Instruments AG
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt

using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Reflection;
using System.Security.Permissions;
using System.Runtime.InteropServices;


namespace PCL_LockIn_Amplifier_Test
{
    public partial class Form1 : Form
    {
        [DllImport("Lockin.dll",
            EntryPoint = "_SetUsedDevicePerIndex",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern int SetUsedDevicePerIndex(int index);
 
        [DllImport("Lockin.dll",
            EntryPoint = "_SetLockInFreq",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern double SetLockInFreq(double freq);

        [DllImport("Lockin.dll",
            EntryPoint = "_SetLockInAmpl",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern double SetLockInAmpl(double Ampl);

        [DllImport("Lockin.dll",
            EntryPoint = "_GetLockInChannel",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern double GetLockInChannel(int Channel);

        [DllImport("Lockin.dll",
            EntryPoint = "_SetLockInHardGain",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern int SetLockInHardGain(int Channel);

        [DllImport("Lockin.dll",
            EntryPoint = "_SetLockInTimeConst",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern int SetLockInTimeConst(int TimeConstIndex);

        [DllImport("Lockin.dll",
            EntryPoint = "_SetLockInRollOff",
            CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Auto, SetLastError = false)]
        public static extern int SetLockInRollOff(int TimeConstIndex);


        public Form1()
        {
            InitializeComponent();

            // init:
            comboBox2.SelectedIndex = 2;   // Lockin Channel
            comboBox1.SelectedIndex = 5;   // Time constant
            comboBox3.SelectedIndex = 1;   // RollOff
            SetLockInAmpl(Convert.ToDouble(textBox1.Text));
            SetLockInFreq(Convert.ToDouble(textBox2.Text));
        }
        private void button1_Click(object sender, EventArgs e)
        {
            SetLockInAmpl(Convert.ToDouble(textBox1.Text));
        }

        private void button2_Click(object sender, EventArgs e)
        {
            SetLockInFreq(Convert.ToDouble(textBox2.Text));
        }

        private void timer1_Tick(object sender, EventArgs e)
        {
            //double Value = GetLockInChannel(2);
            //label3.Text = "R:    " + Value.ToString("0.000000 V");
            double Value = GetLockInChannel(comboBox2.SelectedIndex);
            if (comboBox2.SelectedIndex==3)
                label3.Text = Value.ToString("0.000000") + " °";
            else 
                label3.Text = Value.ToString("0.000000") + " V";
        }


        private void DynamicChanged(object sender, EventArgs e)
        {
            if (radioButton1.Checked)
            {
                SetLockInHardGain(1);
            }
            else if (radioButton2.Checked)
            {
                SetLockInHardGain(10);
            }
            else
            {
                SetLockInHardGain(100);
            }
        }

        private void comboBox1_SelectedIndexChanged(object sender, EventArgs e)
        {
            SetLockInTimeConst(comboBox1.SelectedIndex);
        }

        private void comboBox3_SelectedIndexChanged(object sender, EventArgs e)
        {
            SetLockInRollOff(comboBox3.SelectedIndex);
        }
    }
}
