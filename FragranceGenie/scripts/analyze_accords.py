#!/usr/bin/env python3
"""
Analyze accords and notes from the database to help design quiz structure.
"""

import sys
from supabase import create_client, Client
import pandas as pd
from collections import Counter

SUPABASE_URL = "https://xhdsyftrvrjxenqbcefc.supabase.co"
SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhoZHN5ZnRydnJqeGVucWJjZWZjIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2MzQxMDgzOSwiZXhwIjoyMDc4OTg2ODM5fQ.g4PWh4tKd6ZCOXpc8J-SgH6Lb9SPya0nmhYM_Py2rz0"

def analyze_data():
    """Analyze accords and notes from the database."""
    supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)
    
    # Fetch all fragrances
    response = supabase.table('fragrances').select('accord1,accord2,accord3,accord4,accord5,top_notes,middle_notes,base_notes').execute()
    
    fragrances = response.data
    
    # Collect all accords
    all_accords = []
    all_notes = []
    
    for f in fragrances:
        # Collect accords
        for i in range(1, 6):
            accord = f.get(f'accord{i}')
            if accord:
                all_accords.append(accord.lower().strip())
        
        # Collect notes
        for note_type in ['top_notes', 'middle_notes', 'base_notes']:
            notes = f.get(note_type, [])
            if isinstance(notes, list):
                for note in notes:
                    if note:
                        all_notes.append(note.lower().strip())
    
    # Count occurrences
    accord_counts = Counter(all_accords)
    note_counts = Counter(all_notes)
    
    print("=" * 60)
    print("UNIQUE ACCORDS IN DATABASE")
    print("=" * 60)
    print(f"\nTotal unique accords: {len(accord_counts)}")
    print("\nAccords (sorted by frequency):")
    for accord, count in accord_counts.most_common():
        print(f"  - {accord}: {count} fragrances")
    
    print("\n" + "=" * 60)
    print("TOP 30 MOST COMMON NOTES")
    print("=" * 60)
    for note, count in note_counts.most_common(30):
        print(f"  - {note}: {count} fragrances")
    
    # Save to file for reference
    with open('accords_analysis.txt', 'w') as f:
        f.write("UNIQUE ACCORDS\n")
        f.write("=" * 60 + "\n")
        for accord, count in accord_counts.most_common():
            f.write(f"{accord}: {count}\n")
        
        f.write("\n\nTOP 50 NOTES\n")
        f.write("=" * 60 + "\n")
        for note, count in note_counts.most_common(50):
            f.write(f"{note}: {count}\n")
    
    print("\n" + "=" * 60)
    print("Analysis saved to accords_analysis.txt")
    print("=" * 60)
    
    return accord_counts, note_counts

if __name__ == "__main__":
    analyze_data()

