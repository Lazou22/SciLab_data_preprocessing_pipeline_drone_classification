function file_list = get_all_wavs_recursive(dir_path) // Define function to find all .wav files in a folder and its subfolders
    file_list = []; // Create an empty list to store the found files
    items = listfiles(fullfile(dir_path, "*")); // Get a list of every file and folder inside the current path
    
    if isempty(items) then // Check if the folder is empty
        return; // Stop if there is nothing to look at
    end // End of empty check
    
    for k = 1:size(items, "*") // Start a loop to check every item found
        if isdir(items(k)) then // Check if the item is a subfolder
            file_list = [file_list; get_all_wavs_recursive(items(k))]; // If it is a folder, search inside it as well (recursion)
        else // If the item is a file
            [p, f, ext] = fileparts(items(k)); // Split the file path into its parts to get the extension
            if convstr(ext, "l") == ".wav" then // Check if the file extension is .wav (ignoring capitalization)
                file_list = [file_list; items(k)]; // If it is a .wav file, add it to our list
            end // End of extension check
        end // End of folder/file check
    end // End of the loop
endfunction // End of the function
