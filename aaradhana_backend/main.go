package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	"aaradhana_backend/routes"

	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"
	"github.com/joho/godotenv"
)

func main() {
	// Load environment variables from .env file
	if err := godotenv.Load(); err != nil {
		log.Println("Warning: .env file not found, using system environment variables")
	}

	// Create a new Fiber app
	app := fiber.New(fiber.Config{
		AppName: "Aaradhana Backend v1.0.0",
	})

	// Middleware setup
	// Recovery middleware to handle panics
	app.Use(recover.New())

	// Logger middleware
	app.Use(logger.New(logger.Config{
		Format: "[${ip}]:${port} ${status} - ${method} ${path}\n",
	}))

	// CORS middleware configuration
	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowMethods: "GET,POST,PUT,DELETE,OPTIONS,PATCH",
		AllowHeaders: "Origin,Content-Type,Authorization",
	}))

	// Open database connection
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		log.Fatal("DATABASE_URL environment variable is required")
	}

	db, err := sql.Open("pgx", dbURL)
	if err != nil {
		log.Fatalf("Database connection error: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Fatalf("Database ping error: %v", err)
	}

	db.SetMaxOpenConns(10)

	// Register all routes
	routes.RegisterRoutes(app, db)

	// Global error handler
	app.Use(func(c *fiber.Ctx) error {
		return c.Status(fiber.StatusNotFound).JSON(fiber.Map{
			"error": "Route not found",
		})
	})

	// Start the server
	port := 3000
	addr := fmt.Sprintf(":%d", port)
	log.Printf("Starting Aaradhana Backend on %s\n", addr)

	if err := app.Listen(addr); err != nil {
		log.Fatalf("Server error: %v\n", err)
	}
}
