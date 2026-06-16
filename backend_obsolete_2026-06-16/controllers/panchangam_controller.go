package controllers

import (
    "aaradhana-backend/services"
    "aaradhana-backend/utils"

    "github.com/gofiber/fiber/v2"
)

// PanchangamController handles HTTP requests for the Panchangam module.
type PanchangamController struct {
    service *services.PanchangamService
}

// NewPanchangamController creates a new PanchangamController instance.
func NewPanchangamController(service *services.PanchangamService) *PanchangamController {
    return &PanchangamController{service: service}
}

// GetPanchangam handles GET /api/panchangam.
func (c *PanchangamController) GetPanchangam(ctx *fiber.Ctx) error {
    data := c.service.GetPanchangamData()
    return utils.SuccessResponse(ctx, fiber.StatusOK, data)
}

// GetSlots handles GET /api/slots?date=YYYY-MM-DD.
func (c *PanchangamController) GetSlots(ctx *fiber.Ctx) error {
    date := ctx.Query("date")

    if date == "" {
        return utils.ErrorResponse(ctx, fiber.StatusBadRequest, "date query parameter is required")
    }

    if !utils.IsValidDate(date) {
        return utils.ErrorResponse(ctx, fiber.StatusBadRequest, "date must be in YYYY-MM-DD format")
    }

    slots := c.service.GetSlotsByDate(date)
    return utils.SuccessResponse(ctx, fiber.StatusOK, slots)
}
