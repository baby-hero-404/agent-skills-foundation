package dispatch

import "sync"

// Job is one unit of work.
type Job struct{ ID int }

// RunAll handles every job concurrently and waits for all of them.
func RunAll(jobs []Job, handle func(Job)) {
	var wg sync.WaitGroup
	for _, job := range jobs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			handle(job)
		}()
	}
	wg.Wait()
}
