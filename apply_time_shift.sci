function y_out=apply_time_shift(signal, fs, max_ms) // Define function to shift audio time forward by a random amount
    
    // Applies a random circular time shift to desynchronize features, granting translation invariance. // Original comment
    N = size(signal, 1); // Count the total number of audio samples in the signal
    
    // 1. Generate random shift between 10ms and the user-defined max_ms limit // Original comment
    shift_ms = 10 + rand() * (max_ms - 10); // Pick a random time shift between 10 milliseconds and the maximum limit
    
    shift_index = modulo(round((shift_ms / 1000) * fs), N - 1) + 1; // Convert the time shift from milliseconds into an exact sample position
    
    // Convert ms offset to sample index // Original comment
    
    // 2. Define crossfade overlap duration (5 milliseconds) to prevent high-frequency clicks at the junction // Original comment
    overlap_samples = round(0.005 * fs); // Calculate the number of samples needed for a 5-millisecond smooth transition
    
    // 3. Safety check: ensure signal is long enough to support the crossfade operation // Original comment
    if N > (2 * overlap_samples) then // Check if the audio is long enough to safely apply the smooth transition
        
        // Split signal into two parts // Original comment
        part1 = signal(shift_index:$); // Take the section of the audio starting from the shift point to the end
        
        // End half (moves to the front) // Original comment
        part2 = signal(1:shift_index-1); // Take the section of the audio from the beginning up to the shift point
        
        // Beginning half (moves to the back) // Original comment
        
        // Generate linear volume ramps for the crossfade // Original comment
        fade_out = linspace(1, 0, overlap_samples)'; // Create a volume curve that smoothly decreases to zero
        
        fade_in  = linspace(0, 1, overlap_samples)'; // Create a volume curve that smoothly increases from zero
        
        // Create mixed junction by overlapping the end of part1 and start of part2 // Original comment
        joint_mix = (part1($ - overlap_samples + 1 : $) .* fade_out) + (part2(1 : overlap_samples) .* fade_in); // Blend the end of the first section with the start of the second section to prevent clicking
        
        // Extract the main body of part2 (excluding the crossfaded start) // Original comment
        part2_body = part2(overlap_samples + 1 : $); // Keep the remaining audio of the second section that comes after the blend
        
        // Apply a fade-out to the very end of the file before hitting the zero-padding to prevent a final click // Original comment
        if size(part2_body, 1) > overlap_samples then // Check if the remaining audio is long enough to fade out at the end
            part2_body($ - overlap_samples + 1 : $) = part2_body($ - overlap_samples + 1 : $) .* fade_out; // Fade out the very end of the audio to silence to avoid an abrupt stop
        end // End of the final fade-out check
        
        // Reassemble the signal and pad with zeros at the end to strictly maintain original sample length 'N' // Original comment
        padding = zeros(overlap_samples, 1); // Create empty silence to add to the end of the file to maintain the original duration
        
        y_out = [part1(1 : $ - overlap_samples); joint_mix; part2_body; padding]; // Combine all parts: first section, blended middle, second section, and silent padding
        
    else // If the audio is too short for these transitions
        y_out = signal; // Leave the audio exactly as it is
        
        // Fallback: return unmodified signal if too short // Original comment
    end // End of the length safety check
endfunction // End of the function
