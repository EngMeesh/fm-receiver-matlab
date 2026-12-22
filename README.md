# FM receiver and spectrum analysis in MATLAB

**Meshal Alamri** · Electrical Engineering · King Abdulaziz University

Can a peak in an FM spectrum tell you what you will hear? At **88.6 MHz** I saw activity but heard only noise. At **89.9 MHz** I heard clear Quran recitation in two separate recordings. I used a MATLAB receiver to compare the spectrum with the audio I could actually recover.

| SDR recordings | Complex samples | Frequencies tested | Listening tests |
| ---: | ---: | ---: | ---: |
| 10 | 780 million | 31 | 38 |

![MATLAB plot comparing the full and averaged spectra from the 91 MHz recording](results/91MHz.png)

*In this recording I heard recitation at 89.9 MHz, music at 91.6 MHz and speech at 92.0 MHz. The upper plot shows the full FFT. The lower plot averages 1,190 FFT magnitudes.*

## Run the demo

Requires MATLAB and Signal Processing Toolbox. Open the folder containing both MATLAB files in MATLAB and run this command.

```matlab
fm_demo
```

[The demo](fm_demo.m) generates two synthetic FM channels and plots the input spectrum and recovered audio spectra. It checks that the dominant tones are within 4 Hz of **1,000 Hz** and **2,200 Hz**. The expected final message is `Both tone checks passed.` No external recordings or radio hardware are required. The demo does not play sound.

## How the receiver works

1. **Find candidate channels.** Compare the full FFT with the mean magnitude of 65,536-sample blocks. Shorter blocks give wider frequency bins. Averaging smooths the spectrum.
2. **Tune one channel.** Subtract the recording center from the desired station frequency. For 89.9 MHz in the 89 MHz recording, the offset is +900 kHz. Mix down by 900 kHz.
3. **Isolate and decimate.** Apply a 401-tap FIR filter with a 105 kHz cutoff. Reduce the sampling rate from 2.6 MS/s to 260 kS/s.
4. **Demodulate.** Multiply each sample by the conjugate of the preceding sample. The angle of that product measures the phase change between samples.
5. **Recover mono audio.** Low-pass filter at 15 kHz, apply 50 microsecond de-emphasis and resample to 48 kHz.

[The receiver function](fm_receive.m) also accepts a vector of complex I/Q samples at 2.6 MS/s. For a capture centered at 89 MHz with a target of 89.9 MHz, use the following call after loading your own data into `iq`.

```matlab
[audio, Fa] = fm_receive(iq, 900e3);
```

## Results from the recorded signals

I tested seven frequencies in overlapping captures. Across the 31 distinct frequencies, I could distinguish a single program on 16. I marked the other 15 as unconfirmed because the audio was faint, noisy or mixed. These are listening judgments. They do not establish transmitter identities or quantify signal-to-noise ratio.

[Review all 38 listening observations](results/listening.csv)

| Recording center | Listening observation |
| --- | --- |
| [89 MHz](results/89MHz.png) | Noise at 88.6 MHz despite visible activity |
| [91 MHz](results/91MHz.png) | Three clear programs, including a second check at 89.9 MHz |
| [97 MHz](results/97MHz.png) | Clear music at 97.0 and 98.1 MHz among five candidates |
| [105 MHz](results/105MHz.png) | Music and advertisements still recognizable on two noisy channels |
| [107 MHz](results/107MHz.png) | Clear news at 106.6 and 107.7 MHz |

## Project scope

This portfolio version grew out of my EE 429 Digital Signal Processing lab. The course provided the recorded I/Q data. I ran the MATLAB experiments, reviewed the spectra, selected frequencies and documented what I heard. I used AI assistance for code development, debugging, interpretation and documentation.

The figures and listening log summarize the original experiment. The standalone demo uses generated signals to make the receiver easy to try. Reproducing the recorded plots requires the original course data, which is excluded along with the lab submission and extracted audio.
