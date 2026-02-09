"""
Script to load Yellow Taxi data (Jan-Jun 2024) to Google Cloud Storage
"""
import os
from google.cloud import storage
import requests

# Configuration
PROJECT_ID = "your-project-id"  # Replace with your GCP project ID
BUCKET_NAME = "your-bucket-name"  # Replace with your GCS bucket name
BASE_URL = "https://d37ci6vzurychx.cloudfront.net/trip-data"

# Files to download (Jan 2024 - Jun 2024)
FILES = [
    "yellow_tripdata_2024-01.parquet",
    "yellow_tripdata_2024-02.parquet",
    "yellow_tripdata_2024-03.parquet",
    "yellow_tripdata_2024-04.parquet",
    "yellow_tripdata_2024-05.parquet",
    "yellow_tripdata_2024-06.parquet",
]

def download_file(url, local_filename):
    """Download file from URL"""
    print(f"Downloading {local_filename}...")
    with requests.get(url, stream=True) as r:
        r.raise_for_status()
        with open(local_filename, 'wb') as f:
            for chunk in r.iter_content(chunk_size=8192):
                f.write(chunk)
    print(f"Downloaded {local_filename}")

def upload_to_gcs(bucket_name, source_file_name, destination_blob_name):
    """Upload file to GCS bucket"""
    storage_client = storage.Client(project=PROJECT_ID)
    bucket = storage_client.bucket(bucket_name)
    blob = bucket.blob(destination_blob_name)
    
    print(f"Uploading {source_file_name} to gs://{bucket_name}/{destination_blob_name}...")
    blob.upload_from_filename(source_file_name)
    print(f"File {source_file_name} uploaded to {destination_blob_name}.")

def main():
    """Main function to download and upload files"""
    # Create data directory if it doesn't exist
    os.makedirs("data", exist_ok=True)
    
    for file_name in FILES:
        # Download file
        url = f"{BASE_URL}/{file_name}"
        local_path = f"data/{file_name}"
        
        try:
            download_file(url, local_path)
            
            # Upload to GCS
            upload_to_gcs(BUCKET_NAME, local_path, file_name)
            
            # Optional: Remove local file after upload
            os.remove(local_path)
            print(f"Removed local file {local_path}")
            
        except Exception as e:
            print(f"Error processing {file_name}: {str(e)}")
    
    print("\nAll files processed!")

if __name__ == "__main__":
    main()
