// =============================================================================
// MAIN SCRIPT
// =============================================================================
clear; clc; // Clears the memory and the console output
cd("C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE"); // Sets the current working directory

disp("=== DEMARRAGE DE L AUTOMATISATION DU PIPELINE ==="); // Prints a start-up message
disp("Chargement des briques logicielles..."); // Informs the user that modules are being loaded
fichiers_modules = listfiles("Modules/*.sci"); // Lists all .sci files in the specified directory

if ~isempty(fichiers_modules) then // Checks if the file list is not empty
    for m = 1:size(fichiers_modules, "*") // Loops through each file found
        exec(fichiers_modules(m), -1); // Executes the Scilab script without outputting command echo
    end // Ends the execution loop
    disp(" -> " + string(size(fichiers_modules, "*")) + " modules charges avec succes !"); // Confirms successful load
else // Executes if no modules were found
    error("Critical Error: No module (.sci) found in Modules folder."); // Stops execution and displays an error
end // Ends the conditional check

// =============================================================================
// GLOBAL CONFIGURATION BLOCK
// =============================================================================
disp("Loading global configuration parameters..."); // Displays status
// --- 1. DIRECTORIES & EXPERIMENT IDENTIFICATION ---
CONFIG_TEST_NAME           = "LP5k_TS150_23_500s"; // Sets the unique name for this test run
CONFIG_OUTPUT_BASE         = "C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE\EXPORTS"; // Base path for outputs
CONFIG_NOISE_DIR           = "C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE\Noise_raw"; // Path for noise samples
chemin_entree = "C:\Users\hugol\OneDrive\Documents\Stage\PIPELINE_DRONE\Audio_raw_audrok"; // Path for source audio files

// --- 2. DATASET SPLIT & SIZING ---
CONFIG_TRAIN_SPLIT         = 0.80; // Sets the training/testing ratio
TARGET_DURATION_SECONDS = 500; // Target total duration for dataset selection
CONFIG_RANDOM_SEED         = 23;   // Defines seed for reproducible random processes

// --- 3. BASE AUDIO PROCESSING ---
CONFIG_TARGET_FS           = 16000; // Standard target sampling frequency
CONFIG_NORMALIZE_RAW       = %T;    // Toggle for raw audio normalization

// --- 4. AUGMENTATION TOGGLES & PARAMETERS ---
CONFIG_AUG_WHITE_NOISE     = %F; // Toggle for white noise augmentation
CONFIG_WN_SNR_DB           = 0;    // Target SNR for white noise
CONFIG_AUG_AMBIENT_NOISE   = %F; // Toggle for ambient noise augmentation
CONFIG_AN_SNR_DB           = 0;    // Target SNR for ambient noise
CONFIG_AUG_LOWPASS         = %T; // Toggle for low-pass filtering
CONFIG_LP_CUTOFF_HZ        = 5000;  // Cutoff frequency for low-pass filter
CONFIG_AUG_TIMESHIFT       = %T; // Toggle for circular time shift
CONFIG_TS_MAX_MS           = 150;   // Max time shift in milliseconds
CONFIG_AUG_WARPING         = %F; // Toggle for time warping
CONFIG_WARP_ALPHAS         = [1.2,1]; // Speed scaling factors for warping

disp(" -> Configuration set for test: " + CONFIG_TEST_NAME); // Displays the active test name
// --- 5. PRNG INITIALIZATION ---
if CONFIG_RANDOM_SEED <> 0 then // Checks if a specific seed is provided
    grand("setsd", CONFIG_RANDOM_SEED); // Sets the seed for reproducibility
    disp(" -> PRNG Seed locked to: " + string(CONFIG_RANDOM_SEED)); // Confirms seed usage
else // If seed is 0
    grand("setsd", getdate("s")); // Uses system time as seed for randomness
    disp(" -> PRNG Seed set to random (system clock)."); // Confirms random seed usage
end // Ends seed initialization

dossiers_classes = listfiles(fullfile(chemin_entree, "*")); // Lists all subfolders in the raw audio directory

// =============================================================================
// STEP 2 : DATASET SPLITTING AND PROCESSING
// =============================================================================
target_fs = CONFIG_TARGET_FS; // Assigns the target sample rate to a local variable
for i = 1:size(dossiers_classes, "*") // Iterates through each drone class folder
    chemin_dossier_drone = dossiers_classes(i); // Stores the path of the current drone class
    nom_drone = basename(chemin_dossier_drone); // Gets the folder name to identify the drone type
    
    // Define paths incorporating the unique test name
    chemin_sortie_train = fullfile(CONFIG_OUTPUT_BASE, CONFIG_TEST_NAME, "TRAIN", nom_drone); // Sets train path
    chemin_sortie_test  = fullfile(CONFIG_OUTPUT_BASE, CONFIG_TEST_NAME, "TEST", nom_drone); // Sets test path
    // Create the directories
    mkdir(chemin_sortie_train); // Creates train directory
    mkdir(chemin_sortie_test); // Creates test directory
    
    if isdir(chemin_dossier_drone) then // Verifies if the path is a valid directory
        disp("--- Processing class : " + nom_drone + " ---"); // Displays the current processing step
        // 1. Get raw list
        raw_files = get_all_wavs_recursive(chemin_dossier_drone); // Recursively lists all .wav files
        // 2. Standardize paths to ensure duplicates are detected
        standardized_paths = pathconvert(raw_files, %f, %t); // Converts paths to internal standard format
        // 3. Force uniqueness
        fichiers_wav = unique(standardized_paths); // Removes duplicate file paths
        // 4. Diagnostic Print
        disp("Files found for " + nom_drone + ": " + string(size(fichiers_wav, "*"))); // Displays file count

        if ~isempty(fichiers_wav) then // Checks if files were found
            fichiers_wav = grand(1, "prm", fichiers_wav); // Randomly shuffles the file list
            // 1. Initialize variables
            current_duration = 0; // Starts duration counter at zero
            selected_files = []; // Initializes empty list for chosen files
            // 2. Accumulate files until target is met
            for k = 1:size(fichiers_wav, "*") // Loops through files to build dataset
                [y, fs] = wavread(fichiers_wav(k)); // Reads the current .wav file
                file_duration = max(size(y)) / fs; // Calculates file duration

                // Add to list if under target
                if (current_duration + file_duration) <= TARGET_DURATION_SECONDS then // Checks target duration limit
                    selected_files = [selected_files; fichiers_wav(k)]; // Appends file to selection
                    current_duration = current_duration + file_duration; // Updates total duration
                end // Ends duration check
                
                // Exit loop if target reached
                if current_duration >= TARGET_DURATION_SECONDS then 
                    break; 
                end // Ends loop exit check
            end // Ends file accumulation loop
            // 3. Define Train/Test split based on the accumulated total
            n_selected = size(selected_files, "*"); // Gets total count of selected files
            index_split = floor(n_selected * 0.8); // Determines split index (80% training)
            train_files = selected_files(1:index_split); // Segregates training files
            test_files  = selected_files(index_split+1:$); // Segregates testing files
            // 4. Debug check
            disp("Class: " + nom_drone + " | Files selected: " + string(n_selected) + " | Total Duration: " + string(current_duration) + "s"); // Displays processing status

            // PROCESS TRAIN FILES
            for j = 1:size(train_files, "*") // Iterates through training files
                [signal, fs] = load_and_format_audio(train_files(j), CONFIG_TARGET_FS); // Loads and standardizes audio
                
                // 1. Export Clean Reference
                nom_fichier_raw = fullfile(chemin_sortie_train, nom_drone + "._clean_" + string(j) + ".wav"); // Names clean file
                wavwrite(signal, fs, nom_fichier_raw); // Writes clean reference to disk
                
                // 2. Sequential Augmentation Processing
                signal_aug = signal; // Initializes augmented signal variable
                
                if CONFIG_AUG_WHITE_NOISE then // Checks if white noise is active
                    signal_aug = add_white_noise(signal_aug, CONFIG_WN_SNR_DB); // Adds white noise
                end // Ends white noise check
                
                if CONFIG_AUG_AMBIENT_NOISE then // Checks if ambient noise is active
                    signal_aug = add_ambient_noise(signal_aug, fs, CONFIG_AN_SNR_DB, CONFIG_NOISE_DIR); // Adds ambient noise
                end // Ends ambient noise check
                
                if CONFIG_AUG_LOWPASS then // Checks if low-pass filter is active
                    signal_aug = apply_lowpass_filter(signal_aug, fs, CONFIG_LP_CUTOFF_HZ); // Applies low-pass filter
                end // Ends filter check
                
                if CONFIG_AUG_TIMESHIFT then // Checks if time shift is active
                    signal_aug = apply_time_shift(signal_aug, fs, CONFIG_TS_MAX_MS); // Applies time shift
                end // Ends time shift check
                
                // 3. Warping and Export
                if CONFIG_AUG_WARPING then // Checks if warping is active
                    // Applies warping to the sequentially augmented signal
                    warped_signals = apply_droneprint_warping(signal_aug, CONFIG_WARP_ALPHAS); // Generates warped variations
                    
                    // Iterates through the generated variations to export them individually
                    for w = 1:length(warped_signals) // Loops through warped signals
                        // Appends the warp index to the filename to prevent overwriting
                        nom_fichier_aug = fullfile(chemin_sortie_train, nom_drone + "._aug_" + string(j) + "_w" + string(w) + ".wav"); // Names warped file
                        wavwrite(warped_signals(w), fs, nom_fichier_aug); // Writes warped file to disk
                    end // Ends warping loop
                else // Standard export if warping is disabled
                    // Standard export if warping is disabled
                    nom_fichier_aug = fullfile(chemin_sortie_train, nom_drone + "._aug_" + string(j) + ".wav"); // Names augmented file
                    wavwrite(signal_aug, fs, nom_fichier_aug); // Writes augmented file
                end // Ends warping condition
            end // Ends training files loop
            
            // PROCESS TEST FILES
            for k = 1:size(test_files, "*") // Iterates through the testing file subset
                [signal, fs] = load_and_format_audio(test_files(k), target_fs); // Loads and standardizes test file
                
                nom_fichier_sortie = fullfile(chemin_sortie_test, nom_drone + "._clean_" + string(k) + ".wav"); // Names test file
                wavwrite(signal, target_fs, nom_fichier_sortie); // Writes baseline test file
            end // Ends testing files loop
                    
            disp("=> Done ! Train and Test exported for " + nom_drone); // Confirms completion for class
        else // Executes if all files in the class folder were unreadable or empty
            disp(" -> Folder ignored (No valid files)."); // Indicates class was skipped
        end // Ends the valid file condition block
    end // Ends the directory validation block
end // Ends the main loop for iterating through drone classes

disp("====================================================="); // Final separator
disp("AUTOMATION COMPLETE ! All folders processed."); // Final completion message
disp("====================================================="); // Final separator
