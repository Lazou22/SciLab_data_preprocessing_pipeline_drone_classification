function list_signals = apply_droneprint_warping(signal, alphas_array) // Define function to change the speed of an audio signal by multiple factors
    
    list_signals = list(); // Create an empty list to store the new modified signals
    N_orig = size(signal, 1); // Get the total number of audio samples in the original signal
    
    t_orig = linspace(0, 1, N_orig)'; // Create a timeline from 0 to 1 for the original audio samples
    
    for i = 1:length(alphas_array) // Start a loop to go through each speed change factor provided
        alpha = alphas_array(i); // Get the current speed change factor
        
        if alpha == 1.0 then // Check if the factor is 1.0 (which means no speed change)
            list_signals(i) = signal; // Keep the audio exactly as it is and add it to the list
        else // If the factor is not 1.0 (speed needs to change)
            N_new = round(N_orig / alpha); // Calculate how many audio samples the new changed signal will have
            t_new = linspace(0, 1, N_new)'; // Create a new timeline from 0 to 1 for the new sample count
            
            y_warped = interp1(t_orig, signal, t_new, "linear"); // Estimate new audio data points to stretch or squash the audio to the new timeline
            list_signals(i) = y_warped; // Add the newly modified audio to the list
        end // End of the speed check condition
    end // End of the loop going through the factors
endfunction // End of the function
