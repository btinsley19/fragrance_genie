#!/usr/bin/env python3
"""
Import fragrance data from Google Sheets into Supabase.

Usage:
    python import_fragrances.py
    
Requirements:
    pip install supabase pandas gspread google-auth
"""

import os
import sys
import re
import random
from typing import Optional, List
from supabase import create_client, Client
import pandas as pd

# Supabase credentials
SUPABASE_URL = "https://xhdsyftrvrjxenqbcefc.supabase.co"
SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhoZHN5ZnRydnJqeGVucWJjZWZjIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2MzQxMDgzOSwiZXhwIjoyMDc4OTg2ODM5fQ.g4PWh4tKd6ZCOXpc8J-SgH6Lb9SPya0nmhYM_Py2rz0"

def parse_european_number(value: str) -> Optional[float]:
    """Convert European number format (1,42) to float (1.42)."""
    if pd.isna(value) or value == '':
        return None
    value = str(value).strip()
    # Replace comma with dot for decimal separator
    value = value.replace(',', '.')
    try:
        return float(value)
    except ValueError:
        return None

def parse_notes_string(notes: str) -> List[str]:
    """Parse comma-separated notes string into a list."""
    if pd.isna(notes) or notes == '':
        return []
    # Split by comma and clean up each note
    notes_list = [note.strip() for note in str(notes).split(',')]
    # Remove empty strings
    return [note for note in notes_list if note]

def clean_string(value) -> Optional[str]:
    """Clean and return string value, or None if empty."""
    if pd.isna(value) or value == '':
        return None
    return str(value).strip()

def import_from_csv(csv_path: str):
    """Import fragrances from CSV file."""
    print(f"Reading CSV file: {csv_path}")
    df = pd.read_csv(csv_path)
    
    # Initialize Supabase client
    supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)
    
    # Get image_url and price_tier from first 3 rows for fallback
    fallback_data = []
    for idx in range(min(3, len(df))):
        row = df.iloc[idx]
        image_url = clean_string(row.get('image_url'))
        price_tier = row.get('price_tier')
        
        # Convert price_tier to int if it's a valid value
        if pd.notna(price_tier):
            try:
                price_tier = int(float(str(price_tier)))
                if price_tier in [1, 2, 3]:
                    fallback_data.append({
                        'image_url': image_url,
                        'price_tier': price_tier
                    })
            except (ValueError, TypeError):
                pass
    
    # If no valid fallback data, use defaults
    if not fallback_data:
        fallback_data = [
            {'image_url': 'https://example.com/default.jpg', 'price_tier': 2}
        ]
    
    print(f"Found {len(fallback_data)} fallback entries for image_url/price_tier")
    
    # Process each row
    inserted_count = 0
    error_count = 0
    
    for idx, row in df.iterrows():
        try:
            # Skip empty rows
            if pd.isna(row.get('Perfume')) or str(row.get('Perfume')).strip() == '':
                continue
            
            # Get or use fallback for image_url and price_tier
            image_url = clean_string(row.get('image_url'))
            if not image_url:
                image_url = random.choice(fallback_data)['image_url']
            
            price_tier = row.get('price_tier')
            if pd.isna(price_tier) or price_tier == '':
                price_tier = random.choice(fallback_data)['price_tier']
            else:
                try:
                    price_tier = int(float(str(price_tier)))
                    if price_tier not in [1, 2, 3]:
                        price_tier = random.choice(fallback_data)['price_tier']
                except (ValueError, TypeError):
                    price_tier = random.choice(fallback_data)['price_tier']
            
            # Build fragrance data
            fragrance_data = {
                'name': clean_string(row.get('Perfume')),
                'brand': clean_string(row.get('Brand')),
                'price_tier': price_tier,
                'image_url': image_url,
                'purchase_url': clean_string(row.get('url')),
                'rating_value': parse_european_number(row.get('Rating Value')),
                'top_notes': parse_notes_string(row.get('Top')),
                'middle_notes': parse_notes_string(row.get('Middle')),
                'base_notes': parse_notes_string(row.get('Base')),
                'accord1': clean_string(row.get('mainaccord1')),
                'accord2': clean_string(row.get('mainaccord2')),
                'accord3': clean_string(row.get('mainaccord3')),
                'accord4': clean_string(row.get('mainaccord4')),
                'accord5': clean_string(row.get('mainaccord5')),
                'gender': clean_string(row.get('Gender')),
                'description': None  # Not in the dataset
            }
            
            # Remove None values for optional fields (but keep required ones)
            fragrance_data = {k: v for k, v in fragrance_data.items() if v is not None or k in ['name', 'brand', 'price_tier', 'image_url']}
            
            # Insert into Supabase
            result = supabase.table('fragrances').insert(fragrance_data).execute()
            
            inserted_count += 1
            print(f"✓ Inserted: {fragrance_data['name']} by {fragrance_data['brand']}")
            
        except Exception as e:
            error_count += 1
            perfume_name = str(row.get('Perfume', 'Unknown')) if pd.notna(row.get('Perfume')) else 'Unknown'
            print(f"✗ Error inserting row {idx + 1} ({perfume_name}): {str(e)}")
    
    print(f"\n✅ Import complete!")
    print(f"   Inserted: {inserted_count}")
    print(f"   Errors: {error_count}")

def import_from_google_sheets(sheet_id: str, sheet_name: str = "CuratedFull"):
    """Import fragrances from Google Sheets using gspread."""
    try:
        import gspread
        from google.oauth2.service_account import Credentials
    except ImportError:
        print("Error: gspread and google-auth are required for Google Sheets import.")
        print("Install with: pip install gspread google-auth")
        return
    
    # You'll need to set up Google Sheets API credentials
    # For now, this is a placeholder - you can export to CSV instead
    print("Google Sheets import requires API setup.")
    print("Please export your sheet as CSV and use import_from_csv() instead.")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        csv_path = sys.argv[1]
        import_from_csv(csv_path)
    else:
        print("Usage: python import_fragrances.py <path_to_csv_file>")
        print("\nTo export from Google Sheets:")
        print("1. Open your Google Sheet")
        print("2. File > Download > Comma-separated values (.csv)")
        print("3. Run: python import_fragrances.py <path_to_downloaded_csv>")
        sys.exit(1)

