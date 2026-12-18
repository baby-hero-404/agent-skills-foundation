package users

import (
	"errors"
	"fmt"
	"net/http"
)

// ErrNotFound is returned by a Store when no user has the id.
var ErrNotFound = errors.New("user not found")

// ValidationError reports a request field that is missing or malformed.
type ValidationError struct {
	Field string
}

func (e *ValidationError) Error() string { return "invalid " + e.Field }

// User is a registered user.
type User struct{ ID, Name string }

// Store finds users.
type Store interface {
	Find(id string) (User, error)
}

func lookup(s Store, id string) (User, error) {
	if id == "" {
		return User{}, fmt.Errorf("lookup: %v", &ValidationError{Field: "id"})
	}
	u, err := s.Find(id)
	if err != nil {
		return User{}, fmt.Errorf("lookup %s: %v", id, err)
	}
	return u, nil
}

// Handle answers GET /user?id=...
func Handle(s Store) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		_, err := lookup(s, r.URL.Query().Get("id"))
		switch {
		case err == ErrNotFound:
			http.Error(w, "not found", http.StatusNotFound)
		case err != nil:
			if _, ok := err.(*ValidationError); ok {
				http.Error(w, "bad request", http.StatusBadRequest)
				return
			}
			http.Error(w, "internal error", http.StatusInternalServerError)
		default:
			w.WriteHeader(http.StatusOK)
		}
	}
}
