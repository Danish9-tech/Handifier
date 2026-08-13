import { type NextRequest, NextResponse } from "next/server"

// This is a simplified API route for signup
// In a real application, you would store user data in a database
// and generate a JWT or session token

export async function POST(request: NextRequest) {
  try {
    const { firstName, lastName, email, password } = await request.json()

    if (!firstName || !lastName || !email || !password) {
      return NextResponse.json({ error: "All fields are required" }, { status: 400 })
    }

    // In a real application, you would:
    // 1. Check if the email is already in use
    // 2. Hash the password
    // 3. Store the user in a database

    // Simulate a delay to mimic a real API call
    await new Promise((resolve) => setTimeout(resolve, 500))

    // Return a mock user object and token
    return NextResponse.json({
      user: {
        id: "1",
        firstName,
        lastName,
        email,
        preferredLanguage: "en",
      },
      token: "mock-jwt-token",
    })
  } catch (error) {
    console.error("Error in signup API:", error)
    return NextResponse.json({ error: "Failed to process signup request" }, { status: 500 })
  }
}

