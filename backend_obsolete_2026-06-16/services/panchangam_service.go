package services

import "aaradhana-backend/models"

// PanchangamService handles business logic for the Panchangam module.
type PanchangamService struct{}

// NewPanchangamService creates a new PanchangamService instance.
func NewPanchangamService() *PanchangamService {
    return &PanchangamService{}
}

// GetPanchangamData returns the calendar month info and special days.
func (s *PanchangamService) GetPanchangamData() models.PanchangamResponse {
    return mockPanchangamData()
}

// GetSlotsByDate returns the available time slots for a given date.
func (s *PanchangamService) GetSlotsByDate(date string) []models.Slot {
    return mockSlotsData(date)
}

func mockPanchangamData() models.PanchangamResponse {
    return models.PanchangamResponse{
        Month: "April 2024",
        SpecialDays: []models.SpecialDay{
            {Date: "2024-04-08", Type: "auspicious"},
            {Date: "2024-04-10", Type: "rahukalam"},
            {Date: "2024-04-12", Type: "ekadasi"},
            {Date: "2024-04-17", Type: "auspicious"},
            {Date: "2024-04-21", Type: "rahukalam"},
            {Date: "2024-04-25", Type: "ekadasi"},
        },
    }
}

func mockSlotsData(date string) []models.Slot {
    slotsByDate := map[string][]models.Slot{
        "2024-04-08": {
            {ID: 1, Time: "06:30 AM", AvailableSeats: 4, Status: "available"},
            {ID: 2, Time: "07:15 AM", AvailableSeats: 0, Status: "full"},
            {ID: 3, Time: "08:00 AM", AvailableSeats: 2, Status: "selected"},
            {ID: 4, Time: "09:00 AM", AvailableSeats: 6, Status: "available"},
        },
        "2024-04-10": {
            {ID: 1, Time: "06:30 AM", AvailableSeats: 0, Status: "full"},
            {ID: 2, Time: "07:15 AM", AvailableSeats: 3, Status: "available"},
            {ID: 3, Time: "08:00 AM", AvailableSeats: 5, Status: "available"},
            {ID: 4, Time: "05:00 PM", AvailableSeats: 0, Status: "full"},
        },
        "2024-04-12": {
            {ID: 1, Time: "06:30 AM", AvailableSeats: 8, Status: "available"},
            {ID: 2, Time: "07:15 AM", AvailableSeats: 1, Status: "selected"},
            {ID: 3, Time: "06:00 PM", AvailableSeats: 0, Status: "full"},
        },
    }

    if slots, ok := slotsByDate[date]; ok {
        return slots
    }

    return []models.Slot{
        {ID: 1, Time: "06:30 AM", AvailableSeats: 5, Status: "available"},
        {ID: 2, Time: "07:15 AM", AvailableSeats: 0, Status: "full"},
        {ID: 3, Time: "08:00 AM", AvailableSeats: 3, Status: "available"},
        {ID: 4, Time: "09:00 AM", AvailableSeats: 2, Status: "available"},
        {ID: 5, Time: "05:00 PM", AvailableSeats: 0, Status: "full"},
        {ID: 6, Time: "06:00 PM", AvailableSeats: 4, Status: "available"},
    }
}
