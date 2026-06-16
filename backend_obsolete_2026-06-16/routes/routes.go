package routes

import (
    "aaradhana-backend/controllers"
    "aaradhana-backend/services"

    "github.com/gofiber/fiber/v2"
)

// SetupRoutes registers all Panchangam module routes.
func SetupRoutes(app *fiber.App) {
    panchangamService := services.NewPanchangamService()
    panchangamController := controllers.NewPanchangamController(panchangamService)

    api := app.Group("/api")

    api.Get("/panchangam", panchangamController.GetPanchangam)
    api.Get("/slots", panchangamController.GetSlots)
}
