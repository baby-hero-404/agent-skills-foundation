package main

import (
	"database/sql"
	"encoding/json"
	"net/http"
)

var db *sql.DB

func listBookings(w http.ResponseWriter, r *http.Request) {
	rows, err := db.Query("SELECT id, name FROM bookings")
	if err != nil {
		http.Error(w, "database error", http.StatusInternalServerError)
		return
	}
	defer rows.Close()

	var out []map[string]any
	for rows.Next() {
		var id int
		var name string
		rows.Scan(&id, &name)
		out = append(out, map[string]any{"id": id, "name": name})
	}
	json.NewEncoder(w).Encode(out)
}
