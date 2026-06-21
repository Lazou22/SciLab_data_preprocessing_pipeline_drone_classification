function [y_out, fs_out] = load_and_format_audio(filepath, target_fs) // Defines a function taking the file path and target sampling rate as inputs, returning the processed audio array and its sampling rate[cite: 1].
    [y, fs] = wavread(filepath); // Reads the .wav file to extract the audio data matrix (y) and its original sampling frequency (fs)[cite: 2].
    
    if size(y, 1) < size(y, 2) then // Evaluates if the number of rows is fewer than columns, indicating horizontal data orientation[cite: 3].
        y = y'; // Transposes the data matrix to ensure audio samples form a vertical column vector[cite: 4].
    end // Ends the orientation check block.
    
    if size(y, 2) > 1 then // Evaluates if the audio array contains multiple channels (e.g., stereo format)[cite: 5].
        energie_c1 = sum(y(:,1).^2); // Computes the total signal energy of the first channel by summing its squared sample values[cite: 6].
        energie_c2 = sum(y(:,2).^2); // Computes the total signal energy of the second channel by summing its squared sample values[cite: 7].
        if energie_c1 > energie_c2 then // Compares both channel energies to identify the one with the stronger signal.
            y = y(:,1); // Retains only the first channel if it possesses greater energy[cite: 8].
        else // Executes if the second channel energy is greater than or equal to the first channel energy[cite: 9].
            y = y(:,2); // Retains only the second channel[cite: 10].
        end // Ends the channel energy comparison block.
    end // Ends the multi-channel check block.
    
    if fs <> target_fs then // Evaluates if the original sampling frequency differs from the requested target frequency.
        duration = size(y, 1) / fs; // Computes the total audio duration in seconds[cite: 11].
        t_orig = linspace(0, duration, size(y, 1))'; // Generates a column vector of original timestamps for existing samples[cite: 12].
        t_target = linspace(0, duration, round(duration * target_fs))'; // Generates a column vector of new timestamps required for the target sampling rate[cite: 13].
        y_out = interp1(t_orig, y, t_target, "linear"); // Executes 1D linear interpolation to resample the audio array to the newly generated timestamps[cite: 14].
    else // Executes if the original sampling frequency matches the target frequency[cite: 15].
        y_out = y; // Passes the unmodified audio array directly to the output variable[cite: 16].
    end // Ends the resampling block[cite: 17].
    
    if max(abs(y_out)) > 0 then // Checks if the maximum absolute amplitude is greater than zero to prevent division by zero.
        y_out = y_out / max(abs(y_out)); // Normalizes the audio signal so the peak absolute amplitude equals 1[cite: 18].
    end // Ends the normalization block.
    
    fs_out = target_fs; // Assigns the target sampling frequency to the output frequency variable[cite: 19].
endfunction // Terminates the function definition.
