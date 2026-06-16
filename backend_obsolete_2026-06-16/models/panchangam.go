package models

// SpecialDay represents a single marked day on the Panchangam calendar.
type SpecialDay struct {
    Date string `json:"date"` // format: YYYY-MM-DD
    Type string `json:"type"` // auspicious | rahukalam | ekadasi
}

// PanchangamResponse represents the calendar data for a given month.
type PanchangamResponse struct {
    Month       string       `json:"month"`
    SpecialDays []SpecialDay `json:"specialDays"`
}

// Slot represents a single bookable time slot.
type Slot struct {
    ID             int    `json:"id"`
    Time           string `json:"time"`
    AvailableSeats int    `json:"availableSeats"`
    Status         string `json:"status"` // available | full | selected
}
