function dataset_matrix = extract_mfcc_features(signal, fs) // Define function to extract audio features from a signal
    
     // This block sets the analysis window size and other constant settings
    frame_duration = 0.200; // Set the length of each audio chunk to 0.2 seconds
    
    frame_length = round(fs * frame_duration); // Calculate how many audio samples fit into one chunk
    
    frames_count = floor(size(signal, 1) / frame_length); // Calculate total full audio chunks available
    
    num_filters = 40; // Set the number of auditory filters to simulate human hearing
    
    num_ceps = 40; // Set the number of final audio features to extract
    
    alpha = 0.98; // Set a value to balance high and low pitches
    
    N_frame = frame_length; // Save the chunk length into a separate variable
    N_fft = 256; // Set the size of the frequency analysis window for standard calculation
    
    moitie_utile = floor(N_fft / 2); // Calculate half of the analysis window size for the useful audio range
    
    win_hamming = window('hm', N_frame)'; // Create a curve to smooth the edges of each audio chunk
    
  // This block adjusts frequencies to human hearing and generates filters
    min_mel = 2595 * log10(1 + 0 / 700); // Find the bottom limit of the human hearing scale
    max_mel = 2595 * log10(1 + (fs/2) / 700); // Find the top limit of the human hearing scale
    mel_points = linspace(min_mel, max_mel, num_filters + 2); // Create evenly spaced markers across the human hearing scale
    hz_points = 700 * (10.^(mel_points / 2595) - 1); // Convert hearing markers back into standard sound frequencies
    bin_points = floor((N_fft + 1) * hz_points / fs); // Match standard frequencies to specific slots in the analysis tool
    fbank = zeros(num_filters, moitie_utile); // Create an empty grid for the auditory filters
    
    for m = 2:(num_filters + 1) // Start loop to build each auditory filter
        f_m_minus = bin_points(m - 1); // Get the starting point of the current filter
        f_m = bin_points(m); // Get the middle peak of the current filter
        f_m_plus = bin_points(m + 1); // Get the ending point of the current filter
        
        for k = f_m_minus:(f_m - 1) // Loop through the rising left side of the filter
            if k > 0 & k <= moitie_utile then // Check if the slot is within the useful audio range
                fbank(m - 1, k) = (k - f_m_minus) / (f_m - f_m_minus + %eps); // Calculate the upward slope, preventing division errors
            end // End upward slope check
        end // End left side loop
        
        for k = f_m:(f_m_plus - 1) // Loop through the falling right side of the filter
            if k > 0 & k <= moitie_utile then // Check if the slot is within the useful audio range
                fbank(m - 1, k) = (f_m_plus - k) / (f_m_plus - f_m + %eps); // Calculate the downward slope, preventing division errors
            end // End downward slope check
        end // End right side loop
    end // End filter loop
    
     // This block sets up the math to compress data into final features
    matrice_dct = zeros(num_ceps, num_filters); // Create an empty grid for the compression step
    for i = 1:num_ceps // Loop through each final feature
        for j = 1:num_filters // Loop through each auditory filter
            matrice_dct(i, j) = cos(%pi * (i - 1) * (2 * j - 1) / (2 * num_filters)); // Fill the grid with mathematical values for data compression
        end // End filter loop
    end // End feature loop
    
    dataset_matrix = zeros(frames_count, num_ceps + 1); // Create empty table for extracted features and timestamps
    
        // This block processes each chunk, balances sound, and sets volume
    
    for c = 1:frames_count // Loop to process every audio chunk
        frame_raw = signal(((c - 1) * frame_length + 1) : (c * frame_length)); // Cut out the audio for the current chunk
        
        frame_pre = frame_raw; // Make a working copy of the audio chunk
        frame_pre(2:$) = frame_raw(2:$) - alpha * frame_raw(1:$-1); // Boost higher pitches to balance the audio profile
        
        max_val = max(abs(frame_pre)); // Find the loudest peak in this chunk
        if max_val > 0.0001 then // Check if there is actual sound
            frame_pre = frame_pre / max_val; // Adjust chunk volume to hit the maximum limit
        end // End volume check
        
        frame = frame_pre .* win_hamming; // Apply the smoothing curve to soften chunk edges
        
        // This converts sound to frequencies, applies filters, compresses, and saves
        frame_padded = [frame; zeros(max(0, N_fft - N_frame), 1)]; // Add silent padding to fit the frequency analysis tool
        spectre_puissance = (abs(fft(frame_padded)) .^ 2) / N_fft; // Analyze frequencies to measure power at each pitch
        
        log_mel = log((fbank * spectre_puissance(1:moitie_utile)) + 1e-10); // Apply human hearing filters and scale volume logarithmically
        
        mfcc = matrice_dct * log_mel; // Compress filtered data into distinct final audio features
        
        norme_l2 = norm(mfcc); // Measure the overall size of the new features
        if norme_l2 > 1e-10 then // Check if features have valid values
            mfcc = mfcc / norme_l2; // Scale features down proportionally for standardization
        end // End feature scale check
        
        timestamp = (c - 1) * 200; // Calculate the chunk's exact time in milliseconds
        
        dataset_matrix(c, :) = [timestamp, mfcc']; // Save the timestamp and features into a single row
    end // End chunk processing loop
    
endfunction // End function
