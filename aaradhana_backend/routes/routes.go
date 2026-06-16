package routes

import (
	"database/sql"

	"aaradhana_backend/controllers"
	"aaradhana_backend/services"
	"aaradhana_backend/repositories"
	"aaradhana_backend/utils"

	"github.com/gofiber/fiber/v2"
)

// RegisterRoutes sets up all application routes
func RegisterRoutes(app *fiber.App, db *sql.DB) {
	// Initialize repository, service, and controller
	panchangamRepo := repositories.NewPanchangamRepository(db)
	panchangamService := services.NewPanchangamService(panchangamRepo)
	panchangamController := controllers.NewPanchangamController(panchangamService)

	// Health check route
	app.Get("/", func(c *fiber.Ctx) error {
		return utils.MessageOnlyResponse(c, fiber.StatusOK, "Aaradhana Backend Running")
	})

	// API routes
	api := app.Group("/api")

	// Panchangam routes
	api.Get("/panchangam", panchangamController.GetPanchangam)
	api.Get("/slots", panchangamController.GetSlots)
}
