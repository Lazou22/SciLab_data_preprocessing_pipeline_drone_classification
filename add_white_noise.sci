function y_out = add_white_noise(signal, target_snr_db) // Defines a function that adds white noise to an audio signal to reach a target Signal-to-Noise Ratio (SNR).
    
    N = size(signal, 1); // Determines the total number of samples in the input signal vector.
    
    // 2. On calcule la puissance (énergie moyenne) du signal propre.
    signal_power = mean(signal.^2); // Calculates the mean squared power of the clean signal.
    
    raw_noise = grand(N, 1, "nor", 0, 1); // Generates a raw Gaussian white noise array with a mean of 0 and standard deviation of 1, matching the signal's length.
    
    noise_power_target = signal_power / (10^(target_snr_db / 10)); // Calculates the target noise power required to achieve the desired SNR in decibels.
    
    y_noise = signal + (raw_noise * sqrt(noise_power_target)); // Scales the raw noise to the calculated target power and adds it to the original signal.
    
    peak_val = max(abs(y_noise)); // Finds the peak amplitude of the noisy signal
    if peak_val > 1 then // Checks if the signal exceeds the digital clipping limit
        y_out = y_noise / peak_val; // Normalizes the signal to the maximum allowable amplitude
    else // If no clipping is detected
        y_out = y_noise; // Keeps the signal as is
    end // Ends the normalization check
endfunction // Ends the function
