"""
S01_API_call.py: 
1) param dict: have the parameters for the API call
2) get_books function: takes subject and page as input, makes an API call to Open Library, and returns a list of books with their details.
3) error handling: handles timeout, request exceptions, and JSON parsing errors.
4) raise_for_status() - Raise HTTP errors if API returns HTTP 404 or 500
5) main block: calls the get_books function with "python" as the subject and page 1, then prints the details of each book returned.
6) The code uses the requests library to make HTTP GET requests and handle responses.
7) The function returns a list of dictionaries, each containing the title, author, first publish year, and rating of a book.

"""


import requests


def get_books(subject, page):
    url = "https://openlibrary.org/search.json"

    params = {
        "subject": subject,
        "page": page,
        "limit": 5
    }

    try:
        response = requests.get(url, params=params, timeout=10)

        #If API returns HTTP 404 or 500. This statement raises an HTTPError, 
        #which is a subclass of RequestException.
        response.raise_for_status()

        data = response.json()

        books = []

        for book in data.get("docs", []):
            book_details = {
                "title": book.get("title"),
                "author": book.get("author_name"),
                "first_publish_year": book.get("first_publish_year"),
                "rating": book.get("ratings_average")
            }

            books.append(book_details)

        return books

    # raised in case of a timeout while making the HTTP request.
    except requests.exceptions.Timeout:
        print("Request timed out. Please try again.")
        return []

    # raised in case of something went wrong while making the HTTP request.
    except requests.exceptions.RequestException as e:
        print(f"API request failed: {e}")
        return []

    #response.json() can raise a ValueError in case of Invalid JSON or An empty response.
    except ValueError:
        print("Unable to parse API response.")
        return []


# Run the function
if __name__ == "__main__":
    books = get_books("python", 1)

    for book in books:
        print(book)
