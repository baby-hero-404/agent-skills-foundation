package worker

import (
	"context"
	"net/http"
	"sync"
	"time"
)

// Pool delivers webhooks with n workers.
type Pool struct {
	jobs chan string
	wg   sync.WaitGroup
}

// New returns a pool with a small job queue.
func New() *Pool { return &Pool{jobs: make(chan string, 16)} }

// Submit queues a webhook URL for delivery.
func (p *Pool) Submit(url string) { p.jobs <- url }

// Start runs n workers until ctx is canceled.
func (p *Pool) Start(ctx context.Context, n int) {
	for i := 0; i < n; i++ {
		p.wg.Add(1)
		go func() {
			defer p.wg.Done()
			for {
				select {
				case <-ctx.Done():
					return
				case url := <-p.jobs:
					deliver(url)
				}
			}
		}()
	}
}

// Stop waits for the workers to finish.
func (p *Pool) Stop() { p.wg.Wait() }

func deliver(url string) {
	for attempt := 0; attempt < 5; attempt++ {
		resp, err := http.Get(url)
		if err == nil {
			resp.Body.Close()
			return
		}
		time.Sleep(30 * time.Second)
	}
}
