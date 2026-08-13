import { GestureDetector } from "./gesture-detection"
import { FallbackGestureDetector } from "./fallback-gesture-detection"

// This factory will try to use the real gesture detector first,
// and fall back to the simulated one if there's an error
export async function createGestureDetector() {
  try {
    // Try to create the real gesture detector
    const detector = new GestureDetector()
    // Wait a bit to see if initialization succeeds
    await new Promise((resolve) => setTimeout(resolve, 1000))
    return detector
  } catch (error) {
    console.error("Error creating real gesture detector, falling back to simulation:", error)
    return new FallbackGestureDetector()
  }
}

// Create and export a singleton instance
let gestureDetectorInstance: GestureDetector | FallbackGestureDetector | null = null

export async function getGestureDetector() {
  if (!gestureDetectorInstance) {
    gestureDetectorInstance = await createGestureDetector()
  }
  return gestureDetectorInstance
}

// For backward compatibility
export const gestureDetector = {
  async startCamera(videoElement: HTMLVideoElement, canvasElement: HTMLCanvasElement) {
    const detector = await getGestureDetector()
    return detector.startCamera(videoElement, canvasElement)
  },
  async stopCamera() {
    const detector = await getGestureDetector()
    return detector.stopCamera()
  },
  async getSupportedGestures() {
    const detector = await getGestureDetector()
    return detector.getSupportedGestures()
  },
}

