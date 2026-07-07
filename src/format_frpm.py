import os
import glob
import csv

def clean_csv_headers(folder_in, folder_out):
    # Find all CSV files in the target directory
    csv_files = glob.glob(os.path.join(folder_in, '*.csv'))
    
    for file_path in csv_files:
        cleaned_rows = []
        
        # Read the original file
        # 'utf-8-sig' safely handles hidden BOM characters common in government CSVs
        with open(file_path, 'r', encoding='latin1', newline='') as infile:
            reader = csv.reader(infile)
            
            try:
                # 1. Skip the very first line (the title row)
                next(reader)
                
                # 2. Grab the actual header row and strip out all newlines
                raw_header = next(reader)
                # .split() and ' '.join() removes newlines and fixes any weird spacing
                cleaned_header = [' '.join(col.split()) for col in raw_header]
                cleaned_rows.append(cleaned_header)
                
                # 3. Append the remaining data rows exactly as they are
                for row in reader:
                    cleaned_rows.append(row)
                    
            except StopIteration:
                print(f"Skipped {os.path.basename(file_path)}: File is empty or malformed.")
                continue

        # Overwrite the file with the cleaned data
        file_out = os.path.join(folder_out, os.path.basename(file_path))
        with open(file_out, 'w', encoding='latin1', newline='') as outfile:
            writer = csv.writer(outfile)
            writer.writerows(cleaned_rows)
            
        print(f"Cleaned: {file_out}")

clean_csv_headers(r'data/frpm_raw', r'data/frpm')