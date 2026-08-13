"use client"

import { createContext, useContext, useState, useEffect, type ReactNode } from "react"
import { authService, type User } from "@/lib/auth-service"
import { useRouter, usePathname } from "next/navigation"

interface AuthContextType {
  user: User | null
  isAuthenticated: boolean
  isLoading: boolean
  login: (email: string, password: string, remember: boolean) => Promise<{ success: boolean; error?: string }>
  signup: (userData: { firstName: string; lastName: string; email: string; password: string }) => Promise<{
    success: boolean
    error?: string
  }>
  forgotPassword: (email: string) => Promise<{ success: boolean; error?: string }>
  logout: () => void
}

const AuthContext = createContext<AuthContextType | undefined>(undefined)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null)
  const [isAuthenticated, setIsAuthenticated] = useState<boolean>(false)
  const [isLoading, setIsLoading] = useState<boolean>(true)
  const router = useRouter()
  const pathname = usePathname()

  // Initialize auth state
  useEffect(() => {
    const checkAuth = () => {
      const isLoggedIn = authService.isLoggedIn()
      const currentUser = authService.getUser()

      setIsAuthenticated(isLoggedIn)
      setUser(currentUser)
      setIsLoading(false)
    }

    checkAuth()
  }, [])

  // Handle protected routes
  useEffect(() => {
    if (!isLoading) {
      const publicRoutes = ["/login", "/signup", "/forgot-password", "/"]
      const isPublicRoute = publicRoutes.includes(pathname)

      if (!isAuthenticated && !isPublicRoute) {
        // Redirect to login if trying to access protected route while not authenticated
        router.push("/login")
      }
    }
  }, [isAuthenticated, isLoading, pathname, router])

  const login = async (email: string, password: string, remember: boolean) => {
    const result = await authService.login(email, password, remember)
    if (result.success) {
      setUser(authService.getUser())
      setIsAuthenticated(true)
    }
    return result
  }

  const signup = async (userData: { firstName: string; lastName: string; email: string; password: string }) => {
    const result = await authService.signup(userData)
    if (result.success) {
      setUser(authService.getUser())
      setIsAuthenticated(true)
    }
    return result
  }

  const forgotPassword = async (email: string) => {
    return await authService.forgotPassword(email)
  }

  const logout = () => {
    authService.logout()
    setUser(null)
    setIsAuthenticated(false)
    router.push("/login")
  }

  return (
    <AuthContext.Provider
      value={{
        user,
        isAuthenticated,
        isLoading,
        login,
        signup,
        forgotPassword,
        logout,
      }}
    >
      {children}
    </AuthContext.Provider>
  )
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (context === undefined) {
    throw new Error("useAuth must be used within an AuthProvider")
  }
  return context
}

