package utils

import (
    "regexp"

    "github.com/gofiber/fiber/v2"
)

// APIResponse defines the consistent response structure used across
// all Panchangam module endpoints.
type APIResponse struct {
    Success bool        `json:"success"`
    Data    interface{} `json:"data,omitempty"`
    Error   string      `json:"error,omitempty"`
}

// SuccessResponse sends a standardized success JSON response.
func SuccessResponse(ctx *fiber.Ctx, statusCode int, data interface{}) error {
    return ctx.Status(statusCode).JSON(APIResponse{
        Success: true,
        Data:    data,
    })
}

// ErrorResponse sends a standardized error JSON response.
func ErrorResponse(ctx *fiber.Ctx, statusCode int, message string) error {
    return ctx.Status(statusCode).JSON(APIResponse{
        Success: false,
        Error:   message,
    })
}

var dateRegex = regexp.MustCompile(`^\d{4}-\d{2}-\d{2}$`)

// IsValidDate checks whether a string matches the YYYY-MM-DD format.
func IsValidDate(date string) bool {
    return dateRegex.MatchString(date)
}
