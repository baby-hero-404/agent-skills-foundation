package fetch

import "context"

// Page is one downloaded page.
type Page struct {
	URL  string
	Body []byte
}

// Getter downloads one URL.
type Getter func(ctx context.Context, url string) ([]byte, error)

// All downloads every URL. It returns the pages in the order of urls, or the first error.
func All(ctx context.Context, get Getter, urls []string) ([]Page, error) {
	pages := make([]Page, 0, len(urls))
	for _, url := range urls {
		body, err := get(ctx, url)
		if err != nil {
			return nil, err
		}
		pages = append(pages, Page{URL: url, Body: body})
	}
	return pages, nil
}
