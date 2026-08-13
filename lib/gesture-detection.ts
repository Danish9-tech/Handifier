// Enhanced gesture detection using TensorFlow.js and MediaPipe Hands

import * as tf from "@tensorflow/tfjs"
import * as handpose from "@tensorflow-models/handpose"
// Import fingerpose correctly
import fingerpose from "fingerpose"

export interface GestureDetectionResult {
  gesture: string
  confidence: number
  text: string
}

// Define custom gestures for sign language
class SignLanguageGestures {
  // Gesture definitions based on finger positions
  static Hello() {
    const gesture = new fingerpose.GestureDescription("Hello")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.HorizontalRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.HorizontalLeft, 1.0)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.NoCurl)
    return gesture
  }

  static ThankYou() {
    const gesture = new fingerpose.GestureDescription("Thank you")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Middle, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Ring, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Pinky, fingerpose.FingerDirection.VerticalUp, 1.0)
    return gesture
  }

  static Yes() {
    const gesture = new fingerpose.GestureDescription("Yes")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.FullCurl)
    return gesture
  }

  static No() {
    const gesture = new fingerpose.GestureDescription("No")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.HorizontalLeft, 1.0)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.HorizontalRight, 1.0)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.FullCurl)
    return gesture
  }

  static Help() {
    const gesture = new fingerpose.GestureDescription("Help")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.FullCurl)
    return gesture
  }

  static ILoveYou() {
    const gesture = new fingerpose.GestureDescription("I love you")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.DiagonalUpLeft, 1.0)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Pinky, fingerpose.FingerDirection.VerticalUp, 1.0)
    return gesture
  }

  static Please() {
    const gesture = new fingerpose.GestureDescription("Please")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Middle, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Ring, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Pinky, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    return gesture
  }

  static Water() {
    const gesture = new fingerpose.GestureDescription("Water")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.NoCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.NoCurl)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.DiagonalDownRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Middle, fingerpose.FingerDirection.DiagonalDownRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Ring, fingerpose.FingerDirection.DiagonalDownRight, 1.0)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.FullCurl)
    return gesture
  }

  static Food() {
    const gesture = new fingerpose.GestureDescription("Food")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.HalfCurl)
    gesture.addDirection(fingerpose.Finger.Thumb, fingerpose.FingerDirection.DiagonalUpRight, 1.0)
    gesture.addDirection(fingerpose.Finger.Index, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Middle, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Ring, fingerpose.FingerDirection.VerticalUp, 1.0)
    gesture.addDirection(fingerpose.Finger.Pinky, fingerpose.FingerDirection.VerticalUp, 1.0)
    return gesture
  }

  static Medicine() {
    const gesture = new fingerpose.GestureDescription("Medicine")
    gesture.addCurl(fingerpose.Finger.Thumb, fingerpose.FingerCurl.HalfCurl)
    gesture.addCurl(fingerpose.Finger.Index, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Middle, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Ring, fingerpose.FingerCurl.FullCurl)
    gesture.addCurl(fingerpose.Finger.Pinky, fingerpose.FingerCurl.FullCurl)
    return gesture
  }
}

export class GestureDetector {
  private video: HTMLVideoElement | null = null
  private canvas: HTMLCanvasElement | null = null
  private ctx: CanvasRenderingContext2D | null = null
  private stream: MediaStream | null = null
  private isRunning = false
  private model: handpose.HandPose | null = null
  private gestureEstimator: any = null
  private lastGestureDetected: string | null = null
  private gestureConfidence = 0
  private detectionThreshold = 8.5 // Confidence threshold for detection
  private gestureHistory: string[] = [] // Store recent gestures for stability
  private historyLength = 10 // Number of frames to keep in history

  constructor() {
    this.loadModel()
  }

  async loadModel() {
    try {
      // Load TensorFlow.js and the handpose model
      await tf.ready()
      console.log("TensorFlow.js is ready")

      // Load the HandPose model
      this.model = await handpose.load()
      console.log("Handpose model loaded successfully")

      // Initialize the gesture estimator with custom gestures
      this.gestureEstimator = new fingerpose.GestureEstimator([
        SignLanguageGestures.Hello(),
        SignLanguageGestures.ThankYou(),
        SignLanguageGestures.Yes(),
        SignLanguageGestures.No(),
        SignLanguageGestures.Help(),
        SignLanguageGestures.ILoveYou(),
        SignLanguageGestures.Please(),
        SignLanguageGestures.Water(),
        SignLanguageGestures.Food(),
        SignLanguageGestures.Medicine(),
        fingerpose.Gestures.VictoryGesture,
        fingerpose.Gestures.ThumbsUpGesture,
      ])

      console.log("Gesture estimator initialized with custom gestures")
    } catch (error) {
      console.error("Failed to load models:", error)
    }
  }

  async startCamera(videoElement: HTMLVideoElement, canvasElement: HTMLCanvasElement) {
    this.video = videoElement
    this.canvas = canvasElement
    this.ctx = this.canvas.getContext("2d")

    try {
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: {
          facingMode: "user",
          width: { ideal: 640 },
          height: { ideal: 480 },
        },
        audio: false,
      })

      if (this.video) {
        this.video.srcObject = this.stream
        this.video.onloadedmetadata = () => {
          if (this.canvas && this.video) {
            // Set canvas size to match video
            this.canvas.width = this.video.videoWidth
            this.canvas.height = this.video.videoHeight

            // Start detection loop
            this.isRunning = true
            this.detectGestures()
          }
        }
      }
    } catch (error) {
      console.error("Error accessing camera:", error)
    }
  }

  stopCamera() {
    if (this.stream) {
      this.stream.getTracks().forEach((track) => track.stop())
      this.stream = null
    }
    this.isRunning = false
    this.lastGestureDetected = null
    this.gestureConfidence = 0
    this.gestureHistory = []
  }

  private async detectGestures() {
    if (!this.isRunning || !this.video || !this.ctx || !this.canvas || !this.model) return

    try {
      // Draw the video frame on the canvas
      this.ctx.clearRect(0, 0, this.canvas.width, this.canvas.height)
      this.ctx.drawImage(this.video, 0, 0, this.canvas.width, this.canvas.height)

      // Detect hand landmarks
      const predictions = await this.model.estimateHands(this.video)

      if (predictions.length > 0) {
        // Draw hand landmarks
        this.drawHandLandmarks(predictions[0].landmarks)

        // Estimate gestures
        if (this.gestureEstimator) {
          const gesture = this.gestureEstimator.estimate(predictions[0].landmarks, this.detectionThreshold)

          if (gesture.gestures && gesture.gestures.length > 0) {
            // Find the gesture with the highest confidence
            const confidences = gesture.gestures.map((g: any) => g.score)
            const maxConfidence = Math.max(...confidences)
            const gestureIndex = confidences.indexOf(maxConfidence)
            const detectedGesture = gesture.gestures[gestureIndex].name

            // Add to history for stability
            this.gestureHistory.push(detectedGesture)
            if (this.gestureHistory.length > this.historyLength) {
              this.gestureHistory.shift()
            }

            // Only update if we have a stable detection (most common in history)
            const gestureCount: { [key: string]: number } = {}
            let maxCount = 0
            let stableGesture = ""

            for (const g of this.gestureHistory) {
              gestureCount[g] = (gestureCount[g] || 0) + 1
              if (gestureCount[g] > maxCount) {
                maxCount = gestureCount[g]
                stableGesture = g
              }
            }

            // Only update if the gesture is stable enough
            if (maxCount > this.historyLength / 3) {
              // If the gesture has changed, dispatch an event
              if (this.lastGestureDetected !== stableGesture) {
                this.lastGestureDetected = stableGesture
                this.gestureConfidence = maxConfidence

                const result: GestureDetectionResult = {
                  gesture: stableGesture,
                  confidence: maxConfidence,
                  text: stableGesture,
                }

                // Dispatch a custom event with the result
                const event = new CustomEvent("gestureDetected", { detail: result })
                document.dispatchEvent(event)
              }
            }
          }
        }
      } else {
        // No hands detected
        if (this.lastGestureDetected) {
          this.lastGestureDetected = null
          this.gestureConfidence = 0
          this.gestureHistory = []
        }
      }
    } catch (error) {
      console.error("Error in gesture detection:", error)
    }

    // Continue the detection loop
    requestAnimationFrame(() => this.detectGestures())
  }

  private drawHandLandmarks(landmarks: any) {
    if (!this.ctx || !this.canvas) return

    // Draw hand landmarks
    this.ctx.fillStyle = "rgba(0, 255, 0, 0.2)"
    this.ctx.strokeStyle = "rgba(0, 255, 0, 0.8)"
    this.ctx.lineWidth = 2

    // Draw each landmark
    for (let i = 0; i < landmarks.length; i++) {
      const [x, y, z] = landmarks[i]

      // Draw landmark point
      this.ctx.beginPath()
      this.ctx.arc(x, y, 5, 0, 2 * Math.PI)
      this.ctx.fill()

      // Connect landmarks with lines to form the hand skeleton
      if (i > 0) {
        // Connect finger landmarks
        if (i >= 1 && i <= 4) {
          // Thumb
          if (i > 1) this.drawConnection(landmarks[i], landmarks[i - 1])
          if (i === 1) this.drawConnection(landmarks[i], landmarks[0])
        } else if (i >= 5 && i <= 8) {
          // Index finger
          if (i > 5) this.drawConnection(landmarks[i], landmarks[i - 1])
          if (i === 5) this.drawConnection(landmarks[i], landmarks[0])
        } else if (i >= 9 && i <= 12) {
          // Middle finger
          if (i > 9) this.drawConnection(landmarks[i], landmarks[i - 1])
          if (i === 9) this.drawConnection(landmarks[i], landmarks[0])
        } else if (i >= 13 && i <= 16) {
          // Ring finger
          if (i > 13) this.drawConnection(landmarks[i], landmarks[i - 1])
          if (i === 13) this.drawConnection(landmarks[i], landmarks[0])
        } else if (i >= 17 && i <= 20) {
          // Pinky
          if (i > 17) this.drawConnection(landmarks[i], landmarks[i - 1])
          if (i === 17) this.drawConnection(landmarks[i], landmarks[0])
        }
      }
    }

    // Draw palm connections
    this.drawConnection(landmarks[0], landmarks[5])
    this.drawConnection(landmarks[5], landmarks[9])
    this.drawConnection(landmarks[9], landmarks[13])
    this.drawConnection(landmarks[13], landmarks[17])
    this.drawConnection(landmarks[0], landmarks[17])

    // Display the current gesture if detected
    if (this.lastGestureDetected) {
      this.ctx.fillStyle = "rgba(255, 255, 255, 0.8)"
      this.ctx.strokeStyle = "rgba(0, 0, 0, 0.8)"
      this.ctx.lineWidth = 1
      this.ctx.font = "16px Arial"
      this.ctx.fillText(
        `${this.lastGestureDetected} (${Math.round(this.gestureConfidence * 100)}%)`,
        landmarks[0][0],
        landmarks[0][1] - 10,
      )
    }
  }

  private drawConnection(start: number[], end: number[]) {
    if (!this.ctx) return

    this.ctx.beginPath()
    this.ctx.moveTo(start[0], start[1])
    this.ctx.lineTo(end[0], end[1])
    this.ctx.stroke()
  }

  // Get the list of supported gestures
  getSupportedGestures(): string[] {
    return [
      "Hello",
      "Thank you",
      "Yes",
      "No",
      "Help",
      "I love you",
      "Please",
      "Water",
      "Food",
      "Medicine",
      "Victory",
      "Thumbs Up",
    ]
  }
}

export const gestureDetector = new GestureDetector()

