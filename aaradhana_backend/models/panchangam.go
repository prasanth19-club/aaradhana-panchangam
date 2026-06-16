package models

// SpecialDay represents a special day in the panchangam
type SpecialDay struct {
	Date string `json:"date"`
	Type string `json:"type"`
}

// Panchangam represents the panchangam data with special days
type Panchangam struct {
	Month       string       `json:"month"`
	SpecialDays []SpecialDay `json:"specialDays"`
}
