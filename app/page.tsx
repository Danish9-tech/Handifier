"use client"

import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { HandIcon, MessageSquareText, Mic, Settings, User, LogOut, Info } from "lucide-react"
import Link from "next/link"
import { useAuth } from "@/contexts/auth-context"
import { Toaster } from "@/components/ui/toaster"
import { useEffect, useState } from "react"
import { getGestureDetector } from "@/lib/gesture-detection-factory"
import { Badge } from "@/components/ui/badge"

// Declare gestureDetector outside the useEffect hook
let gestureDetector: any

export default function Home() {
  const { isAuthenticated, logout, user } = useAuth()
  const [supportedGestures, setSupportedGestures] = useState<string[]>([])
  const [showGestureInfo, setShowGestureInfo] = useState(false)

  useEffect(() => {
    // Get the list of supported gestures when the component mounts
    if (typeof window !== "undefined") {
      const initializeGestureDetector = async () => {
        gestureDetector = await getGestureDetector()
        const gestures = gestureDetector.getSupportedGestures()
        setSupportedGestures(gestures)
      }

      initializeGestureDetector()
    }
  }, [])

  return (
    <main className="flex min-h-screen flex-col items-center p-4 md:p-24">
      <div className="z-10 max-w-5xl w-full items-center justify-between font-mono text-sm flex">
        <p className="flex items-center justify-center gap-2 font-bold text-xl">
          <HandIcon className="h-6 w-6 text-primary" />
          Handifier
        </p>
        <div className="flex items-center gap-4">
          {isAuthenticated ? (
            <>
              <div className="hidden md:block text-sm">Welcome, {user?.firstName || "User"}</div>
              <Button variant="ghost" size="sm" onClick={logout} className="hidden md:flex">
                <LogOut className="h-4 w-4 mr-2" />
                Sign Out
              </Button>
            </>
          ) : (
            <>
              <Button variant="ghost" size="sm" asChild className="hidden md:flex">
                <Link href="/login">Sign In</Link>
              </Button>
              <Button size="sm" asChild className="hidden md:flex">
                <Link href="/signup">Sign Up</Link>
              </Button>
            </>
          )}
          <Button variant="ghost" size="icon" asChild>
            <Link href="/settings">
              <Settings className="h-5 w-5" />
              <span className="sr-only">Settings</span>
            </Link>
          </Button>
          <Button variant="ghost" size="icon" asChild>
            <Link href="/profile">
              <User className="h-5 w-5" />
              <span className="sr-only">Profile</span>
            </Link>
          </Button>
        </div>
      </div>

      <div className="mt-12 w-full max-w-5xl">
        <Tabs defaultValue="gesture" className="w-full">
          <TabsList className="grid w-full grid-cols-3">
            <TabsTrigger value="gesture">Gesture Detection</TabsTrigger>
            <TabsTrigger value="speech">Speech Conversion</TabsTrigger>
            <TabsTrigger value="chat">AI Chat</TabsTrigger>
          </TabsList>
          <TabsContent value="gesture" className="mt-6">
            <Card>
              <CardHeader>
                <div className="flex justify-between items-center">
                  <div>
                    <CardTitle>Gesture Detection</CardTitle>
                    <CardDescription>Use your camera to detect hand gestures and convert them to text.</CardDescription>
                  </div>
                  <Button variant="outline" size="sm" onClick={() => setShowGestureInfo(!showGestureInfo)}>
                    <Info className="h-4 w-4 mr-2" />
                    Supported Gestures
                  </Button>
                </div>
                {showGestureInfo && (
                  <div className="mt-4 p-4 bg-muted rounded-lg">
                    <h4 className="font-medium mb-2">Supported Gestures:</h4>
                    <div className="flex flex-wrap gap-2">
                      {supportedGestures.map((gesture) => (
                        <Badge key={gesture} variant="secondary">
                          {gesture}
                        </Badge>
                      ))}
                    </div>
                    <p className="text-sm text-muted-foreground mt-2">
                      Position your hand clearly in front of the camera with good lighting for best results.
                    </p>
                  </div>
                )}
              </CardHeader>
              <CardContent>
                <GestureDetection />
              </CardContent>
            </Card>
          </TabsContent>
          <TabsContent value="speech" className="mt-6">
            <Card>
              <CardHeader>
                <CardTitle>Speech Conversion</CardTitle>
                <CardDescription>Convert speech to text or text to speech.</CardDescription>
              </CardHeader>
              <CardContent>
                <SpeechConversion />
              </CardContent>
            </Card>
          </TabsContent>
          <TabsContent value="chat" className="mt-6">
            <Card>
              <CardHeader>
                <CardTitle>AI Chat Assistant</CardTitle>
                <CardDescription>Chat with our AI assistant using text or gestures.</CardDescription>
              </CardHeader>
              <CardContent>
                <ChatInterface />
              </CardContent>
            </Card>
          </TabsContent>
        </Tabs>
      </div>
      <Toaster />
    </main>
  )
}

function GestureDetection() {
  const [isDetecting, setIsDetecting] = useState(false)
  const [detectedText, setDetectedText] = useState("Gesture detection will appear here...")
  const [currentGesture, setCurrentGesture] = useState("No gesture detected")
  const [detector, setDetector] = useState<any>(null)

  useEffect(() => {
    // Initialize the gesture detector
    async function initDetector() {
      const gestureDetector = await getGestureDetector()
      setDetector(gestureDetector)
    }

    initDetector()

    // Listen for gesture detection events
    const handleGestureDetected = (event: any) => {
      const result = event.detail
      setCurrentGesture(`${result.gesture} (${Math.round(result.confidence * 100)}%)`)

      // Update the text display
      if (detectedText === "Gesture detection will appear here...") {
        setDetectedText(result.text)
      } else {
        setDetectedText((prev) => `${prev} ${result.text}`)
      }
    }

    document.addEventListener("gestureDetected", handleGestureDetected)

    return () => {
      document.removeEventListener("gestureDetected", handleGestureDetected)
    }
  }, [detectedText])

  const startCamera = async () => {
    if (!detector) return

    const videoElement = document.getElementById("video") as HTMLVideoElement
    const canvasElement = document.getElementById("canvas") as HTMLCanvasElement

    if (videoElement && canvasElement) {
      await detector.startCamera(videoElement, canvasElement)
      setIsDetecting(true)
    }
  }

  const stopCamera = async () => {
    if (!detector) return

    await detector.stopCamera()
    setIsDetecting(false)
    setCurrentGesture("No gesture detected")
  }

  const clearText = () => {
    setDetectedText("Gesture detection will appear here...")
  }

  return (
    <div className="flex flex-col items-center gap-4">
      <div className="relative w-full aspect-video bg-muted rounded-lg overflow-hidden flex items-center justify-center border">
        <div className="absolute inset-0">
          <video id="video" className="w-full h-full object-cover" autoPlay playsInline />
        </div>
        <div className="absolute bottom-4 left-4 right-4 bg-background/80 backdrop-blur-sm p-4 rounded-lg">
          <p className="text-lg font-medium">
            Detected: <span id="gesture-result">{currentGesture}</span>
          </p>
        </div>
        <canvas id="canvas" className="absolute inset-0 w-full h-full" />
      </div>
      <div className="flex gap-4 w-full">
        <Button className="flex-1" onClick={startCamera} disabled={isDetecting}>
          Start Camera
        </Button>
        <Button className="flex-1" variant="outline" onClick={stopCamera} disabled={!isDetecting}>
          Stop Camera
        </Button>
      </div>
      <div className="w-full mt-4">
        <div className="flex justify-between items-center mb-2">
          <h3 className="font-medium">Converted Text:</h3>
          <Button
            variant="ghost"
            size="sm"
            onClick={clearText}
            disabled={detectedText === "Gesture detection will appear here..."}
          >
            Clear
          </Button>
        </div>
        <div className="w-full min-h-24 p-4 border rounded-lg bg-muted/50">
          <p id="converted-text">{detectedText}</p>
        </div>
      </div>
    </div>
  )
}

function SpeechConversion() {
  return (
    <div className="flex flex-col gap-4">
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="flex flex-col gap-2">
          <h3 className="font-medium">Speech to Text</h3>
          <div className="flex gap-2">
            <Button className="flex gap-2 items-center" id="start-listening">
              <Mic className="h-4 w-4" />
              Start Listening
            </Button>
            <Button variant="outline" id="stop-listening">
              Stop
            </Button>
          </div>
          <div className="w-full min-h-32 p-4 border rounded-lg bg-muted/50 mt-2">
            <p id="speech-to-text-result">Your speech will appear here...</p>
          </div>
        </div>

        <div className="flex flex-col gap-2">
          <h3 className="font-medium">Text to Speech</h3>
          <textarea
            className="w-full min-h-32 p-4 border rounded-lg bg-muted/50"
            placeholder="Type text to convert to speech..."
            id="text-to-speech-input"
          />
          <Button id="speak-text">Speak Text</Button>
        </div>
      </div>
    </div>
  )
}

function ChatInterface() {
  return (
    <div className="flex flex-col gap-4">
      <div className="border rounded-lg bg-muted/50 h-80 overflow-y-auto p-4" id="chat-messages">
        <div className="flex gap-2 mb-4">
          <div className="bg-primary/10 rounded-lg p-3 max-w-[80%]">
            <p className="text-sm font-medium">AI Assistant</p>
            <p>Hello! I'm your Handifier assistant. How can I help you today?</p>
          </div>
        </div>
      </div>

      <div className="flex gap-2">
        <div className="relative flex-1">
          <input
            type="text"
            className="w-full p-3 pr-10 border rounded-lg"
            placeholder="Type your message..."
            id="chat-input"
          />
          <Button variant="ghost" size="icon" className="absolute right-2 top-1/2 transform -translate-y-1/2">
            <HandIcon className="h-5 w-5" />
          </Button>
        </div>
        <Button className="flex gap-2 items-center" id="send-message">
          <MessageSquareText className="h-4 w-4" />
          Send
        </Button>
      </div>
    </div>
  )
}

