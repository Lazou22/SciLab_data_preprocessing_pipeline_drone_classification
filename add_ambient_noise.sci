function y_out = add_ambient_noise(signal, target_fs, target_snr_db, noise_dir) // Define function to mix background noise into an audio signal to reach a specific noise level
    
    // Injects a dynamically sliced ambient noise profile into the signal to reach target SNR. // Original comment
    
    // 1. Locate .wav files using robust listing // Original comment
    search_path = fullfile(noise_dir, "*.wav"); // Create a search path to find all .wav audio files in the folder
    noise_files = ls(search_path); // Get a list of all audio files matching the search path
    
    if isempty(noise_files) then // Check if no audio files were found
        error("Critical Error: No .wav files found in directory."); // Stop the program and show an error message
    end // End of the file check
    
    num_files = size(noise_files, "*"); // Count how many noise files were found
    idx_random = grand(1, 1, "uin", 1, num_files); // Pick a random number between 1 and the total number of files
    fichier_bruit = noise_files(idx_random); // Choose the noise file that matches the random number

    // 2. Load and format the noise // Original comment
    [ambient_audio, fs_bruit] = load_and_format_audio(fichier_bruit, target_fs); // Load the chosen noise file and format it to match the target sample rate

    // 3. Dimensionality check // Original comment
    N_drone = size(signal, 1); // Count the number of audio samples in the main signal
    N_noise = size(ambient_audio, 1); // Count the number of audio samples in the loaded noise file

    // Tile the noise array if it is shorter than the drone signal to prevent pipeline crashes // Original comment
    while N_noise < N_drone // Loop as long as the noise file is shorter than the main signal
        ambient_audio = [ambient_audio; ambient_audio]; // Duplicate the noise file and attach it to itself to make it longer
        N_noise = size(ambient_audio, 1); // Update the count of audio samples for the newly lengthened noise file
    end // End of the loop

    // 4. Dynamic RAM Slicing // Original comment
    valid_start_range = N_noise - N_drone + 1; // Calculate how many different starting points are possible for cutting the noise
    
    if valid_start_range == 1 then // Check if the noise file and main signal are exactly the same length
        start_index = 1; // Start cutting the noise from the very beginning
    else // Otherwise
        start_index = 1 + floor(rand() * valid_start_range); // Pick a random starting point within the valid range
    end // End of the starting point check
    
    end_index = start_index + N_drone - 1; // Calculate the ending point so the cut noise matches the main signal's length
    noise_slice = ambient_audio(start_index : end_index); // Cut out the specific section of noise

    // 5. Power Calculation and Scaling // Original comment
    signal_power = mean(signal.^2); // Calculate the average volume/power of the main signal
    noise_power_current = mean(noise_slice.^2); // Calculate the average volume/power of the cut noise section
    
    if noise_power_current == 0 then // Check if the cut noise section is completely silent
        noise_power_current = 1e-10; // Assign a tiny value to prevent math errors from dividing by zero
    end // End of the silence check

    target_noise_power = signal_power / (10^(target_snr_db / 10)); // Calculate how loud the noise needs to be to hit the target ratio
    scaling_factor = sqrt(target_noise_power / noise_power_current); // Calculate the multiplier needed to adjust the noise to the target volume

    scaled_noise = noise_slice * scaling_factor; // Multiply the noise by the factor to adjust its volume

    // 6. Injection and Normalization // Original comment
    y_combined = signal + scaled_noise; // Mix the adjusted noise with the main signal
  
    // Replace y_out = max(min(y_combined, 1), -1); with: // Original comment
    // Hard clipping limits extreme values without affecting the volume of the drone // Original comment
    y_out = min(max(y_combined, -1), 1); // Limit the volume of the mixed signal to standard digital boundaries to prevent distortion
endfunction // End of the function
