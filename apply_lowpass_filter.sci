function y_out=apply_lowpass_filter(signal, fs, cutoff_freq) // Defines the function to apply a low-pass filter to an audio signal
    
    // Safety cap: cutoff must be strictly less than the Nyquist limit (fs / 2)
    nyquist = fs / 2; // Calculates the Nyquist frequency based on the sampling rate
    if cutoff_freq >= nyquist then // Checks if the requested cutoff frequency exceeds the Nyquist limit
        cutoff_freq = nyquist * 0.99; // Adjusts the cutoff frequency to 99% of the Nyquist limit to ensure stability
    end // Ends the safety cap check
    
    normalized_cutoff = cutoff_freq / fs; // Normalizes the cutoff frequency for filter design
    filter_sys = iir(4, "lp", "butt", [normalized_cutoff, 0], [0, 0]); // Designs a 4th order Butterworth low-pass filter
    y_filtered = flts(signal', filter_sys)'; // Applies the designed filter to the audio signal
    
    // Dynamic peak normalization referencing the correct output variable
    peak_val = max(abs(y_filtered)); // Calculates the peak amplitude of the filtered signal
    if peak_val > 1 then // Checks if the filtered signal exceeds the digital clipping limit
        y_out = y_filtered / peak_val; // Normalizes the amplitude to the maximum allowable limit
    else // If the signal is within safe bounds
        y_out = y_filtered; // Retains the signal as is
    end // Ends the peak normalization check
endfunction // Ends the function
