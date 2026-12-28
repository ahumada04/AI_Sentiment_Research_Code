import csv
import json
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parents[1] / 'data' / 'primary_data'

def prune_survey(source=DATA_DIR / 'survey_data.csv'):
    output = DATA_DIR / 'survey_data_public.csv'
    remove = ['Timestamp', 'gender', 'race', 'age_range']
    cleaned_rows = []

    if Path(source).resolve() == output.resolve():
        raise ValueError('Cannot overwrite the original survey.')

    # Read the survey and remove the four fields from each response
    with open(source, 'r', encoding='utf-8-sig', newline='') as infile:
        reader = csv.DictReader(infile, strict=True)
        header = list(reader.fieldnames or [])
        if len(header) != 24 or len(set(header)) != 24:
            raise ValueError('Expected 24 distinct survey columns.')

        for column in remove:
            header.remove(column)

        for row in reader:
            if None in row or None in row.values():
                raise ValueError('Incomplete or extra survey fields.')
            for column in remove:
                del row[column]
            cleaned_rows.append(row)

    # Save the cleaned copy
    with open(output, 'w', encoding='utf-8', newline='') as outfile:
        writer = csv.DictWriter(outfile, fieldnames=header)
        writer.writeheader()
        writer.writerows(cleaned_rows)
    return output

def aggregate_demographics(source=DATA_DIR / 'survey_data.csv'):
    output = DATA_DIR / 'survey_demographics.json'
    columns = {'age': 'age_range', 'race': 'race', 'gender': 'gender'}
    counts = {'age': {}, 'race': {}, 'gender': {}}

    with open(source, 'r', encoding='utf-8-sig', newline='') as infile:
        for row in csv.DictReader(infile):
            for category, column in columns.items():
                value = row[column].strip()
                totals = counts[category]
                totals[value] = totals.get(value, 0) + 1

    with open(output, 'w', encoding='utf-8') as outfile:
        json.dump(counts, outfile, indent=4, ensure_ascii=False)
    return output

if __name__ == '__main__':
    prune_survey()
    aggregate_demographics()
