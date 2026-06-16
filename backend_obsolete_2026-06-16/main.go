package main

import (
    "log"

    "aaradhana-backend/routes"

    "github.com/gofiber/fiber/v2"
    "github.com/gofiber/fiber/v2/middleware/cors"
    "github.com/gofiber/fiber/v2/middleware/logger"
)

func main() {
    app := fiber.New(fiber.Config{
        AppName: "Aaradhana Panchangam API v1.0",
    })

    app.Use(logger.New())
    app.Use(cors.New(cors.Config{
        AllowOrigins: "*",
        AllowHeaders: "Origin, Content-Type, Accept",
        AllowMethods: "GET, POST, PUT, DELETE, OPTIONS",
    }))

    routes.SetupRoutes(app)

    log.Fatal(app.Listen(":8080"))
}
