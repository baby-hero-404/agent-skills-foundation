package collect

import "context"

// Collect asks every source and returns the answers that succeeded.
func Collect(ctx context.Context, sources []func(context.Context) (string, error)) []string {
	results := make(chan string)
	for _, src := range sources {
		src := src
		go func() {
			v, err := src(ctx)
			if err == nil {
				results <- v
			}
			close(results)
		}()
	}
	var out []string
	for v := range results {
		out = append(out, v)
	}
	return out
}
