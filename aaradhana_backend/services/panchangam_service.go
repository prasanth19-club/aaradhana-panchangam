package services

import (
	"aaradhana_backend/models"
	"aaradhana_backend/repositories"
)

// PanchangamService handles business logic for panchangam operations
type PanchangamService struct {
	repository *repositories.PanchangamRepository
}

// NewPanchangamService creates a new instance of PanchangamService
func NewPanchangamService(repository *repositories.PanchangamRepository) *PanchangamService {
	return &PanchangamService{
		repository: repository,
	}
}

// GetPanchangam retrieves panchangam data from the repository
func (s *PanchangamService) GetPanchangam() (*models.Panchangam, error) {
	return s.repository.GetPanchangam()
}

// GetAvailableSlots retrieves available slots for a specific date
func (s *PanchangamService) GetAvailableSlots(date string) ([]models.Slot, error) {
	if date == "" {
		return []models.Slot{}, nil
	}

	return s.repository.GetSlotsByDate(date)
}
