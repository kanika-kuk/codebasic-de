# Python Data Engineering Exercises

This repository contains Python exercises covering API integration, pagination, asynchronous programming, multiprocessing, CSV processing, memory optimization, and unit testing.

## 1. Project Structure

```text
   S05_python_advance_assessment
      data/
          starter/
          sales.csv
      
      S01_API_call.py
      S02_pagination_incremental.py
      S03_sync_async.py
      S04_serial_vs_parallel.py
      S05_file_streaming.py
      
      S06_pricing/
          S06_pricing.py
          test_S06_pricing.py
```

## 2. Run Solutions 1–5

Keep all scripts for the first five solutions inside the `S05_python_advance_assessment` folder.
Open the terminal in the repository and execute:

```bash
python S01_API_call.py
python S02_pagination_incremental.py
python S03_sync_async.py
python S04_serial_vs_parallel.py
python S05_file_streaming.py
```

**Note:** Solution 5 reads the CSV using `data/sales.csv`. Keep the file in the specified location.

## 3. Run Pricing Tests (Solution 6)

Run from the `S05_python_advance_assessment/S06_pricing` folder.:

```bash
pytest
```

Keep `S06_pricing.py` and `test_S06_pricing.py` together inside the `S06_pricing` folder.

## 4. Dependencies

Install the required libraries:

```bash
pip install requests pandas pytest
```

Other modules used, such as `asyncio`, `os`, `time`, and `concurrent.futures`, are included in Python's standard library.

