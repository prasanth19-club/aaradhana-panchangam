package controllers

import (
	"aaradhana_backend/services"
	"aaradhana_backend/utils"

	"github.com/gofiber/fiber/v2"
)

// PanchangamController handles HTTP requests for panchangam operations
type PanchangamController struct {
	service *services.PanchangamService
}

// NewPanchangamController creates a new instance of PanchangamController
func NewPanchangamController(service *services.PanchangamService) *PanchangamController {
	return &PanchangamController{
		service: service,
	}
}

// GetPanchangam handles GET /api/panchangam request
func (pc *PanchangamController) GetPanchangam(c *fiber.Ctx) error {
	panchangam, err := pc.service.GetPanchangam()
	if err != nil {
		return utils.ErrorResponse(c, fiber.StatusInternalServerError, err.Error())
	}

	return utils.SuccessResponse(c, fiber.StatusOK, panchangam)
}

// GetSlots handles GET /api/slots request with date query parameter
func (pc *PanchangamController) GetSlots(c *fiber.Ctx) error {
	date := c.Query("date")

	if date == "" {
		return utils.ErrorResponse(c, fiber.StatusBadRequest, "date query parameter is required")
	}

	slots, err := pc.service.GetAvailableSlots(date)
	if err != nil {
		return utils.ErrorResponse(c, fiber.StatusInternalServerError, err.Error())
	}

	return utils.SuccessResponse(c, fiber.StatusOK, slots)
}
