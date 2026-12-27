"""

S05_file_streaming.py
1) Read CSV in chunks and calculate revenue by genre
2) get(genre, 0) - returns the current total for the genre, or 0 if it's not yet in 
                   the dictionary. Add the revenue from this chunk to the total for 
                   that genre if it exists, or initialize it if not. 
3) Read one chunk for memory optimization - __next__() fetches the next item from an iterator.
4) memory_usage- to compare Memory before and after optimization
5) deep=True includes memory used by object/string values and .sum() calculates total memory used by all columns.
6) Optimize data types - Category stores unique values efficiently instead of repeatedly storing the same text. 
                         float32 uses half the memory of float64, though it has less numerical precision.

"""
import pandas as pd

# 1. Read CSV in chunks and calculate revenue by genre
def file_streaming():
    chunk_size = 10000
    genre_revenue = {}

    for chunk in pd.read_csv("data/sales.csv", chunksize=chunk_size):

        # Calculate revenue for each genre in this chunk
        result = chunk.groupby("genre")["price"].sum()
        
        # Add chunk results to overall totals
        for genre, revenue in result.items():
            # get(genre, 0) - returns the current total for the genre, 
            # or 0 if it's not yet in the dictionary
            # Add the revenue from this chunk to the total for that genre if it exists, 
            # or initialize it if not. 
            genre_revenue[genre] = genre_revenue.get(genre, 0) + revenue

    print("Total revenue by genre:")
    print(genre_revenue)


    # 2. Read one chunk for memory optimization
    # __next__() fetches the next item from an iterator.
    # Because we only want one chunk to demonstrate memory optimization, 
    # not load the entire CSV.
    chunk = pd.read_csv("data/sales.csv", chunksize=chunk_size).__next__()

    # Memory before optimization
    memory_before = chunk.memory_usage(deep=True).sum() / 1024**2

    # data type before
    print("Data types before optimization:")
    print("genre: " + str(chunk["genre"].dtype))
    print("price: " + str(chunk["price"].dtype))

    # Optimize data types
    # Category stores unique values efficiently instead of repeatedly storing the same text.
    # float32 uses half the memory of float64, though it has less numerical precision.
    chunk["genre"] = chunk["genre"].astype("category")
    chunk["price"] = chunk["price"].astype("float32")

    # data type after
    print("Data types after optimization:")
    print("genre: " + str(chunk["genre"].dtype))
    print("price: " + str(chunk["price"].dtype))

    # Memory after optimization
    # deep=True includes memory used by object/string values.
    # .sum() calculates total memory used by all columns.
    memory_after = chunk.memory_usage(deep=True).sum() / 1024**2

    print("\nMemory before:", round(memory_before, 2), "MB")
    print("Memory after:", round(memory_after, 2), "MB")

    print(
        "Memory reduced:",
        round(memory_before - memory_after, 2),
        "MB"
    )


if __name__ == "__main__":
    file_streaming()