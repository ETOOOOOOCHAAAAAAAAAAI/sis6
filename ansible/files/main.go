package main

import (
	"encoding/json"
	"net/http"
	"time"
)

type RatesResponse struct {
	Service   string             `json:"service"`
	Status    string             `json:"status"`
	Timestamp string             `json:"timestamp"`
	Base      string             `json:"base"`
	Rates     map[string]float64 `json:"rates"`
}

func main() {
	http.HandleFunc("/api/rates", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(RatesResponse{
			Service:   "CurEx-API",
			Status:    "operational",
			Timestamp: time.Now().UTC().Format(time.RFC3339),
			Base:      "USD",
			Rates: map[string]float64{
				"KZT": 495.50,
				"EUR": 0.92,
				"RUB": 92.40,
			},
		})
	})
	http.ListenAndServe("127.0.0.1:8080", nil)
}