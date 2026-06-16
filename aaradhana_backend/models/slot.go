package models

// Slot represents a booking slot at the temple
type Slot struct {
	ID             int    `json:"id"`
	Time           string `json:"time"`
	AvailableSeats int    `json:"availableSeats"`
	Status         string `json:"status"`
}
