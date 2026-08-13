"use client"

import type React from "react"

import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { Switch } from "@/components/ui/switch"
import { Label } from "@/components/ui/label"
import { useEffect, useState } from "react"
import { useToast } from "@/hooks/use-toast"
import ProtectedRoute from "@/components/protected-route"
import { Toaster } from "@/components/ui/toaster"

export default function SettingsPage() {
  const { toast } = useToast()
  const [settings, setSettings] = useState({
    darkMode: false,
    highContrast: false,
    fontSize: "medium",
    autoStart: false,
    showGuides: true,
    detectionSpeed: "balanced",
    autoListen: false,
    voiceType: "female",
    saveData: true,
    analytics: false,
  })

  // Initialize dark mode based on system preference
  useEffect(() => {
    if (typeof window !== "undefined") {
      const isDarkMode = document.documentElement.classList.contains("dark")
      setSettings((prev) => ({ ...prev, darkMode: isDarkMode }))
    }
  }, [])

  const handleToggleChange = (name: string) => {
    setSettings((prev) => {
      const newSettings = { ...prev, [name]: !prev[name as keyof typeof prev] }

      // Apply dark mode changes immediately
      if (name === "darkMode") {
        if (newSettings.darkMode) {
          document.documentElement.classList.add("dark")
        } else {
          document.documentElement.classList.remove("dark")
        }
      }

      return newSettings
    })
  }

  const handleSelectChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const { name, value } = e.target
    setSettings((prev) => ({ ...prev, [name]: value }))
  }

  const handleClearData = () => {
    // Simulate clearing data
    toast({
      title: "Data cleared",
      description: "All your data has been cleared successfully.",
    })
  }

  return (
    <ProtectedRoute>
      <main className="flex min-h-screen flex-col items-center p-4 md:p-24">
        <div className="z-10 max-w-5xl w-full items-center justify-between font-mono text-sm flex">
          <Button variant="ghost" size="icon" asChild>
            <Link href="/">
              <ArrowLeft className="h-5 w-5" />
              <span className="sr-only">Back</span>
            </Link>
          </Button>
          <p className="font-bold text-xl">Settings</p>
          <div className="w-5" />
        </div>

        <div className="mt-12 w-full max-w-md">
          <Card>
            <CardHeader>
              <CardTitle>Application Settings</CardTitle>
              <CardDescription>Customize your Handifier experience</CardDescription>
            </CardHeader>
            <CardContent>
              <div className="space-y-6">
                <div className="space-y-4">
                  <h3 className="text-lg font-medium">Appearance</h3>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="darkMode">Dark Mode</Label>
                    <Switch
                      id="darkMode"
                      checked={settings.darkMode}
                      onCheckedChange={() => handleToggleChange("darkMode")}
                    />
                  </div>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="highContrast">High Contrast</Label>
                    <Switch
                      id="highContrast"
                      checked={settings.highContrast}
                      onCheckedChange={() => handleToggleChange("highContrast")}
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="fontSize">Font Size</Label>
                    <select
                      id="fontSize"
                      name="fontSize"
                      className="w-full p-2 border rounded-md"
                      value={settings.fontSize}
                      onChange={handleSelectChange}
                    >
                      <option value="small">Small</option>
                      <option value="medium">Medium</option>
                      <option value="large">Large</option>
                      <option value="xl">Extra Large</option>
                    </select>
                  </div>
                </div>

                <div className="space-y-4">
                  <h3 className="text-lg font-medium">Gesture Detection</h3>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="autoStart">Auto-start camera</Label>
                    <Switch
                      id="autoStart"
                      checked={settings.autoStart}
                      onCheckedChange={() => handleToggleChange("autoStart")}
                    />
                  </div>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="showGuides">Show hand guides</Label>
                    <Switch
                      id="showGuides"
                      checked={settings.showGuides}
                      onCheckedChange={() => handleToggleChange("showGuides")}
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="detectionSpeed">Detection Speed</Label>
                    <select
                      id="detectionSpeed"
                      name="detectionSpeed"
                      className="w-full p-2 border rounded-md"
                      value={settings.detectionSpeed}
                      onChange={handleSelectChange}
                    >
                      <option value="fast">Fast (less accurate)</option>
                      <option value="balanced">Balanced</option>
                      <option value="accurate">Accurate (slower)</option>
                    </select>
                  </div>
                </div>

                <div className="space-y-4">
                  <h3 className="text-lg font-medium">Speech Settings</h3>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="autoListen">Auto-listen mode</Label>
                    <Switch
                      id="autoListen"
                      checked={settings.autoListen}
                      onCheckedChange={() => handleToggleChange("autoListen")}
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="voiceType">Text-to-Speech Voice</Label>
                    <select
                      id="voiceType"
                      name="voiceType"
                      className="w-full p-2 border rounded-md"
                      value={settings.voiceType}
                      onChange={handleSelectChange}
                    >
                      <option value="female">Female</option>
                      <option value="male">Male</option>
                      <option value="neutral">Neutral</option>
                    </select>
                  </div>
                </div>

                <div className="space-y-4">
                  <h3 className="text-lg font-medium">Privacy</h3>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="saveData">Save conversation data</Label>
                    <Switch
                      id="saveData"
                      checked={settings.saveData}
                      onCheckedChange={() => handleToggleChange("saveData")}
                    />
                  </div>
                  <div className="flex items-center justify-between">
                    <Label htmlFor="analytics">Share anonymous usage data</Label>
                    <Switch
                      id="analytics"
                      checked={settings.analytics}
                      onCheckedChange={() => handleToggleChange("analytics")}
                    />
                  </div>
                  <Button variant="outline" className="w-full" onClick={handleClearData}>
                    Clear All Data
                  </Button>
                </div>
              </div>
            </CardContent>
          </Card>
        </div>
        <Toaster />
      </main>
    </ProtectedRoute>
  )
}

