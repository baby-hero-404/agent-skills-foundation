package lookup

import "context"

func first(ctx context.Context, sources [2]func(context.Context) string) (string, error) {
	results := make(chan string)
	for _, read := range sources {
		go func(read func(context.Context) string) {
			results <- read(ctx)
		}(read)
	}
	select {
	case value := <-results:
		return value, nil
	case <-ctx.Done():
		return "", ctx.Err()
	}
}
