// =============================================================================
// PIPELINE VISUALIZATION SCRIPT 
// =============================================================================
clear; clc; clf(); // Clears memory, console, and any open plot windows

// 1. Configuration
drone_dir = "C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE\One_drone_file"; // Path to a sample drone audio file
noise_dir = "C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE\Noise_raw"; // Path to raw noise samples
target_fs = 16000; // Sets the standard target sampling rate

// Augmentation Parameters (Matching Global Configuration)
target_snr_wn = 10; // Sets the Signal-to-Noise Ratio for white noise at 10dB
target_snr_an = 10; // Sets the Signal-to-Noise Ratio for ambient noise at 10dB
lp_cutoff = 3000; // Sets the low-pass filter cutoff frequency to 3000Hz
ts_max_ms = 150; // Sets the maximum time shift to 150 milliseconds
warp_alphas = [1.1]; // Testing with a 10% speed change factor

// Zoom Configuration (0.0s window)
zoom_start = 0.100; // Sets the start time for the zoomed-in plot view
zoom_end   = 0.120; // Sets the end time for the zoomed-in plot view

// 2. Load Modules
disp("Loading modules..."); // Prints progress message to console
exec("Modules/load_and_format_audio.sci", -1); // Loads the audio processing helper function
exec("Modules/add_white_noise.sci", -1); // Loads the white noise generation function
exec("Modules/add_ambient_noise.sci", -1); // Loads the ambient noise injection function
exec("Modules/apply_lowpass_filter.sci", -1); // Loads the low-pass filter function
exec("Modules/apply_time_shift.sci", -1); // Loads the circular time shift function
exec("Modules/apply_droneprint_warping.sci", -1); // Loads the frequency/speed warping function
exec("Modules/get_all_wavs_recursive.sci", -1); // Loads the recursive file searching function

// 3. Fetch and Load a Test File
drone_files = get_all_wavs_recursive(drone_dir); // Searches for all .wav files in the drone directory
if isempty(drone_files) then // Checks if no files were found
    error("Critical Error: No .wav files found in drone_dir."); // Halts script if no audio is available
end // End of empty folder check

selected_file = drone_files(1); // Selects the first available audio file
disp("Visualizing: " + basename(selected_file)); // Prints the name of the file being processed

[sig_orig, fs] = load_and_format_audio(selected_file, target_fs); // Loads and standardizes the audio
N_orig = size(sig_orig, 1); // Gets the total sample count
t_orig = linspace(0, N_orig/fs, N_orig)'; // Generates a time axis based on the sample count and frequency

// 4. Apply Augmentations
sig_wn = add_white_noise(sig_orig, target_snr_wn); // Applies white noise to the original signal
sig_an = add_ambient_noise(sig_orig, target_fs, target_snr_an, noise_dir); // Injects ambient noise into the original signal
sig_lp = apply_lowpass_filter(sig_orig, target_fs, lp_cutoff); // Applies a low-pass filter to the original signal
sig_ts = apply_time_shift(sig_orig, target_fs, ts_max_ms); // Applies a circular time shift to the original signal

warped_list = apply_droneprint_warping(sig_orig, warp_alphas); // Generates a list of speed-warped signals
sig_wp = warped_list(1); // Selects the first warped version
N_wp = size(sig_wp, 1); // Gets the sample count of the warped signal
t_wp = linspace(0, N_wp/fs, N_wp)'; // Generates a corresponding time axis for the warped signal

// Calculate global y-axis bounds for a consistent viewing window
y_max = max(abs(sig_orig)) * 0.6; // Sets the vertical viewing range based on the original signal's max amplitude
if y_max == 0 then y_max = 1; end // Ensures a default range if the signal
