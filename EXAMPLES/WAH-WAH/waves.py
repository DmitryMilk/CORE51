from math import exp, log
import numpy as np
from scipy.signal import butter, lfilter, filtfilt

filename_template = 'waves/wavebp{}.dat'

dp2ff = lambda dp: exp(log(2) * dp / 12) # delta pitch (in semitones) to frequency factor

base_freq = 1 / 128 # ratio to Nyquist frequency (signal period is 256 samples)

saw = np.arange(4096, dtype = np.int8).astype(np.float64)

def bandpass_saw(dp, Q):
    f0 = base_freq * dp2ff(dp)
    half_BW = f0 / Q / 2
    a, b = butter(4, [ f0 - half_BW, f0 + half_BW ], btype = 'band')
    return lfilter(a, b, saw)

def create_waves(n, start, step, Q, amp, phase_shift, debug = False):
    if debug:
        import matplotlib.pyplot as plt
    for i in range(n):
        flt_waveform = bandpass_saw(start + step * i, Q) * amp
        wave256 = flt_waveform[-512 + i*phase_shift: -256 + i*phase_shift].astype(np.int8)
        filename = filename_template.format(i)
        if debug:
            plt.plot(wave256, label = filename)
        with open(filename, 'wb') as fw:
            fw.write(wave256)
    if debug:
        plt.legend()
        plt.show()

if __name__ == '__main__':
    create_waves(9, 13, 1.5, 1.2, 0.4, -8, False)
    print('Waveforms created in waves/ folder')
