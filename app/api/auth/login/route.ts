import { type NextRequest, NextResponse } from "next/server"

// This is a simplified API route for login
// In a real application, you would validate credentials against a database
// and generate a JWT or session token

export async function POST(request: NextRequest) {
  try {
    const { email, password } = await request.json()

    if (!email || !password) {
      return NextResponse.json({ error: "Email and password are required" }, { status: 400 })
    }

    // In a real application, you would validate the credentials against a database
    // For this demo, we'll accept any non-empty email and password

    // Simulate a delay to mimic a real API call
    await new Promise((resolve) => setTimeout(resolve, 500))

    // Return a mock user object and token
    return NextResponse.json({
      user: {
        id: "1",
        firstName: "John",
        lastName: "Doe",
        email: email,
        preferredLanguage: "en",
      },
      token: "mock-jwt-token",
    })
  } catch (error) {
    console.error("Error in login API:", error)
    return NextResponse.json({ error: "Failed to process login request" }, { status: 500 })
  }
}

