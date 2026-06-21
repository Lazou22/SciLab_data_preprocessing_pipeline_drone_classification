function export_to_edge_impulse(dataset_matrix, nom_drone, chemin_fichier) // Define function to save the data to a file format compatible with Edge Impulse
    
    num_cols = size(dataset_matrix, 2); // Count how many columns are in the data table
    
    num_mfcc = num_cols - 1; // Figure out how many columns are audio features by subtracting 1 for the time column
    
    n_rows = size(dataset_matrix, 1); // Count how many rows of data we have
    
    // 1. Header construction // Original comment
    header = "timestamp"; // Start the top row (header) with the word "timestamp"
    
    for i = 1:num_mfcc // Start a loop to create a title for each audio feature column
        header = header + ",mfcc" + string(i); // Add the name of the feature to the top row, separated by a comma
    end // End of the loop
    
    header = header + ",label"; // Add the word "label" at the very end of the top row to identify the drone type
    
    // 2. Vectorized string conversion (Massive speedup) // Original comment
    str_matrix = strsubst(string(dataset_matrix), "D", "e"); // Convert all numbers into text and change Scilab's math format 'D' to 'e' so Edge Impulse understands it
    
    lignes = emptystr(n_rows, 1); // Create an empty list to hold the final rows of text before saving them
    
    // 3. Fast row concatenation (No inner loops) // Original comment
    for i = 1:n_rows // Go through each row of data one by one
        lignes(i) = strcat(str_matrix(i, :), ",") + "," + nom_drone; // Combine all the numbers in the row with commas, and add the drone's name at the very end
    end // End of the row processing loop
    
    // 4. Single-block disk writing // Original comment
    fd = mopen(chemin_fichier, "wt"); // Open a new text file to write the data into
    
    mputl([header; lignes], fd); // Save the top row and all the data rows into the file all at once
    
    mclose(fd); // Close the file safely to ensure it saves correctly
endfunction // End of the function
