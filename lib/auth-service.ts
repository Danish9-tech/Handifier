// Enhanced authentication service with token storage and session management

export interface User {
  id: string
  firstName: string
  lastName: string
  email: string
  preferredLanguage: string
  saveHistory: boolean
}

export class AuthService {
  private currentUser: User | null = null
  private isAuthenticated = false
  private token: string | null = null

  constructor() {
    // Initialize authentication state from localStorage
    this.loadSession()
  }

  private loadSession(): void {
    if (typeof window !== "undefined") {
      try {
        const token = localStorage.getItem("auth_token")
        const userJson = localStorage.getItem("auth_user")

        if (token && userJson) {
          this.token = token
          this.currentUser = JSON.parse(userJson)
          this.isAuthenticated = true
        }
      } catch (error) {
        console.error("Error loading session:", error)
        this.clearSession()
      }
    }
  }

  private saveSession(user: User, token: string): void {
    if (typeof window !== "undefined") {
      localStorage.setItem("auth_token", token)
      localStorage.setItem("auth_user", JSON.stringify(user))
    }
  }

  private clearSession(): void {
    if (typeof window !== "undefined") {
      localStorage.removeItem("auth_token")
      localStorage.removeItem("auth_user")
    }
    this.currentUser = null
    this.isAuthenticated = false
    this.token = null
  }

  async login(email: string, password: string, remember = false): Promise<{ success: boolean; error?: string }> {
    try {
      const response = await fetch("/api/auth/login", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email, password }),
      })

      const data = await response.json()

      if (!response.ok) {
        return { success: false, error: data.error || "Login failed" }
      }

      this.currentUser = data.user
      this.token = data.token
      this.isAuthenticated = true

      if (remember) {
        this.saveSession(data.user, data.token)
      }

      return { success: true }
    } catch (error) {
      console.error("Login error:", error)
      return { success: false, error: "An unexpected error occurred" }
    }
  }

  async signup(userData: {
    firstName: string
    lastName: string
    email: string
    password: string
  }): Promise<{ success: boolean; error?: string }> {
    try {
      const response = await fetch("/api/auth/signup", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(userData),
      })

      const data = await response.json()

      if (!response.ok) {
        return { success: false, error: data.error || "Signup failed" }
      }

      this.currentUser = data.user
      this.token = data.token
      this.isAuthenticated = true
      this.saveSession(data.user, data.token)

      return { success: true }
    } catch (error) {
      console.error("Signup error:", error)
      return { success: false, error: "An unexpected error occurred" }
    }
  }

  async forgotPassword(email: string): Promise<{ success: boolean; error?: string }> {
    try {
      const response = await fetch("/api/auth/forgot-password", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email }),
      })

      const data = await response.json()

      if (!response.ok) {
        return { success: false, error: data.error || "Password reset request failed" }
      }

      return { success: true }
    } catch (error) {
      console.error("Forgot password error:", error)
      return { success: false, error: "An unexpected error occurred" }
    }
  }

  logout(): void {
    this.clearSession()
    // Redirect to login page if on client side
    if (typeof window !== "undefined") {
      window.location.href = "/login"
    }
  }

  getUser(): User | null {
    return this.currentUser
  }

  isLoggedIn(): boolean {
    return this.isAuthenticated
  }

  getToken(): string | null {
    return this.token
  }

  // Method to get authorization headers for API requests
  getAuthHeaders(): HeadersInit {
    return this.token
      ? {
          Authorization: `Bearer ${this.token}`,
          "Content-Type": "application/json",
        }
      : {
          "Content-Type": "application/json",
        }
  }
}

// Create a singleton instance
export const authService = new AuthService()

