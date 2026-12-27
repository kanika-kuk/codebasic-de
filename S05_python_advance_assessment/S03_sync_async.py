"""
S03_sync_async.py: we could have reuse the get_books function from S01_API_call.py 
but to keep the assignment simple and focused on sync vs async, 
I have created a new function get_count which returns the count of books for a given subject.

"""
import requests
import asyncio
import time


# Function to fetch result count for one subject
def get_count(subject):

    url = "https://openlibrary.org/search.json"

    params = {
        "subject": subject,
        "page": 1,
        "limit": 1
    }

    try:
        response = requests.get(url, params=params, timeout=15)
        response.raise_for_status()

        data = response.json()

        return {
            "subject": subject,
            "count": data.get("numFound", 0)
        }

    except requests.exceptions.RequestException as e:
        print(f"Error fetching {subject}: {e}")
        return {"subject": subject, "count": None}

    except ValueError:
        print(f"Invalid JSON response for {subject}")
        return {"subject": subject, "count": None}


# Subjects to search
subjects = ["python", "machine learning", "data science",
            "cloud computing", "artificial intelligence"]


# ------------------------------- ---------------------------------
# SYNCHRONOUS EXECUTION - 
# The next request starts only after the previous request finishes.
# ------------------------------- ---------------------------------

start_time = time.perf_counter()

sync_results = []

for subject in subjects:
    result = get_count(subject)
    sync_results.append(result)

sync_time = time.perf_counter() - start_time

print("Synchronous results:")
for result in sync_results:
    print(result)

print(f"Sync execution time: {sync_time:.2f} seconds")


# ------------------------------------------------------
# ASYNCHRONOUS EXECUTION - 
# create a coroutine for each subject and gather results
# ------------------------------------------------------

async def async_fetch():

    tasks = [
        asyncio.to_thread(get_count, subject)
        for subject in subjects
    ]

    # This schedules all the tasks together and waits until all of them finish.
    results = await asyncio.gather(*tasks)

    return results


start_time = time.perf_counter()

async_results = asyncio.run(async_fetch())

async_time = time.perf_counter() - start_time

print("\nAsynchronous results:")
for result in async_results:
    print(result)

print(f"Async execution time: {async_time:.2f} seconds")
