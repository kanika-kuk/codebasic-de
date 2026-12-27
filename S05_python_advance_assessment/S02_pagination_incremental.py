"""
S02_pagination_incremental.py: 
1) Pull data from an API in a paginated manner and implement incremental loading based on a watermark.
2) pull_books function: takes subject, watermark, and max_pages as input, retrieves books page by page using the get_books function, and filters them based on the watermark.
3) Full load: retrieves all books for the subject "python" up to a maximum of 5 pages, calculates the watermark based on the latest publish year, and prints the count of books retrieved.
4) Incremental load: retrieves books published after the watermark, up to a maximum of 5 pages, and prints the count and details of the books retrieved.
5) The code uses the get_books function from S01_API_call.py to make API calls and handle responses.   

"""
from S01_API_call import get_books


# Pull books page by page. Keeping max pages 5 to control the API calls. 
# In real world scenario, we can keep it as 100 or more depending on the API limits.
def pull_books(subject, watermark=None, max_pages=5):

    all_books = []

    for page in range(1, max_pages + 1):
        books = get_books(subject, page)
        
        # Stop when API returns an empty page
        if not books:
            break

        # Incremental filter
        if watermark is not None:
            books = [
                book for book in books
                if book["first_publish_year"] is not None
                and book["first_publish_year"] > watermark
            ]
        # extend will add the elements of the list to the existing list 
        # instead of creating a nested list
        all_books.extend(books)

    return all_books


# -------------------------------
# FULL LOAD
# -------------------------------

subject = "python"

full_load = pull_books(subject, max_pages=5)

print("Full load count:", len(full_load))

# Calculate watermark
publish_years = [
    book["first_publish_year"]
    for book in full_load
    if book["first_publish_year"] is not None
]

watermark = max(publish_years) if publish_years else None

print("Watermark:", watermark)


# -------------------------------
# INCREMENTAL LOAD - NEXT RUN
# -------------------------------

incremental_load = pull_books(
    subject,
    watermark=watermark,
    max_pages=5
)

print("Incremental load count:", len(incremental_load))

for book in incremental_load:
    print(book)
