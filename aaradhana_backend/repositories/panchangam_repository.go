package repositories

import (
	"database/sql"
	"fmt"

	"aaradhana_backend/models"
)

// PanchangamRepository handles data access for panchangam data
type PanchangamRepository struct {
	db *sql.DB
}

// NewPanchangamRepository creates a new instance of PanchangamRepository
func NewPanchangamRepository(db *sql.DB) *PanchangamRepository {
	return &PanchangamRepository{db: db}
}

// GetPanchangam returns panchangam data with special days
func (r *PanchangamRepository) GetPanchangam() (*models.Panchangam, error) {
	query := `SELECT date, type FROM special_days ORDER BY date`
	rows, err := r.db.Query(query)
	if err != nil {
		return nil, fmt.Errorf("query special_days: %w", err)
	}
	defer rows.Close()

	var specialDays []models.SpecialDay
	for rows.Next() {
		var item models.SpecialDay
		if err := rows.Scan(&item.Date, &item.Type); err != nil {
			return nil, fmt.Errorf("scan special day: %w", err)
		}
		specialDays = append(specialDays, item)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("special_days rows: %w", err)
	}

	var month sql.NullString
	if err := r.db.QueryRow(`SELECT to_char(MIN(date), 'Month YYYY') FROM special_days`).Scan(&month); err != nil {
		if err != sql.ErrNoRows {
			return nil, fmt.Errorf("query month: %w", err)
		}
	}

	return &models.Panchangam{
		Month:       month.String,
		SpecialDays: specialDays,
	}, nil
}

// GetSlotsByDate returns available slots for a specific date
func (r *PanchangamRepository) GetSlotsByDate(date string) ([]models.Slot, error) {
	query := `SELECT id, time, available_seats, status FROM slots WHERE date = $1 ORDER BY time`
	rows, err := r.db.Query(query, date)
	if err != nil {
		return nil, fmt.Errorf("query slots: %w", err)
	}
	defer rows.Close()

	var slots []models.Slot
	for rows.Next() {
		var slot models.Slot
		if err := rows.Scan(&slot.ID, &slot.Time, &slot.AvailableSeats, &slot.Status); err != nil {
			return nil, fmt.Errorf("scan slot: %w", err)
		}
		slots = append(slots, slot)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("slots rows: %w", err)
	}

	return slots, nil
}
