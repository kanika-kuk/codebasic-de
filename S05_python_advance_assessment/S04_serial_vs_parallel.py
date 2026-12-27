"""

S04_serial_vs_parallel.py
1) BOOK_GENRES: A list of genres to process.
3) TOTAL_CORES: Gets the total number of CPU cores available on the machine.
4) score_book function: Takes a book as input and performs a CPU-heavy scoring calculation,
5) process_genre function: Takes a genre as input, pulls books for that genre, scores each book, and returns the total score for that genre.
6) main function: Executes the processing of genres both serially and in parallel, measures the time taken for each execution, and compares the results.

"""
import os
import time
from concurrent.futures import ProcessPoolExecutor
from S02_pagination_incremental import pull_books

# Genres from our Open Library assignment
BOOK_GENRES = [
    "python", "science fiction", "history",
    "romance", "fantasy", "technology"
]

TOTAL_CORES = os.cpu_count()


def score_book(book):
    score = 0

    # CPU-heavy scoring calculation
    for i in range(200):
        score += (i * 13) % 7
    return score % 5


def process_genre(genre):
    print(f"Processing {genre}")

    books = pull_books(genre, max_pages=5)

    total = 0
    for book in books:
        total += score_book(book)

    return genre, total


def main():
    print("Total CPU cores available:", TOTAL_CORES)

    # SERIAL EXECUTION
    print("\nSERIAL EXECUTION")
    start = time.perf_counter()

    serial_results = []
    for genre in BOOK_GENRES:
        serial_results.append(process_genre(genre))

    serial_time = time.perf_counter() - start

    print("Serial time:", round(serial_time, 2), "seconds")

    # PARALLEL EXECUTION
    print("\nPARALLEL EXECUTION")
    start = time.perf_counter()

    with ProcessPoolExecutor(
        # this will ensure we don't create more processes than we have genres to process
        max_workers=min(TOTAL_CORES or 1, len(BOOK_GENRES))
    ) as pool:
        parallel_results = list(pool.map(process_genre, BOOK_GENRES))

    parallel_time = time.perf_counter() - start

    print("Parallel time:", round(parallel_time, 2), "seconds")

    # COMPARE RESULTS
    print("\nRESULTS MATCH:", serial_results == parallel_results)

    print("\nSerial time:", round(serial_time, 2), "seconds")
    print("Parallel time:", round(parallel_time, 2), "seconds")


if __name__ == "__main__":
    main()
