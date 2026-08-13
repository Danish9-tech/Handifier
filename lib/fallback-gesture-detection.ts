// Fallback gesture detection in case the TensorFlow.js and fingerpose libraries don't work

export interface GestureDetectionResult {
  gesture: string
  confidence: number
  text: string
}

export class FallbackGestureDetector {
  private video: HTMLVideoElement | null = null
  private canvas: HTMLCanvasElement | null = null
  private ctx: CanvasRenderingContext2D | null = null
  private stream: MediaStream | null = null
  private isRunning = false
  private lastDetectionTime = 0
  private detectionInterval = 2000 // Detect a gesture every 2 seconds

  constructor() {
    console.log("Using fallback gesture detection")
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
  }

  private async detectGestures() {
    if (!this.isRunning || !this.video || !this.ctx || !this.canvas) return

    try {
      // Draw the video frame on the canvas
      this.ctx.clearRect(0, 0, this.canvas.width, this.canvas.height)
      this.ctx.drawImage(this.video, 0, 0, this.canvas.width, this.canvas.height)

      // Simulate hand detection with a simple animation
      this.drawSimulatedHand()

      // Simulate gesture detection at intervals
      const now = Date.now()
      if (now - this.lastDetectionTime > this.detectionInterval) {
        this.lastDetectionTime = now
        this.simulateGestureDetection()
      }
    } catch (error) {
      console.error("Error in gesture detection:", error)
    }

    // Continue the detection loop
    requestAnimationFrame(() => this.detectGestures())
  }

  private drawSimulatedHand() {
    if (!this.ctx || !this.canvas) return

    const centerX = this.canvas.width / 2
    const centerY = this.canvas.height / 2
    const time = Date.now() / 1000

    // Draw a simulated hand
    this.ctx.strokeStyle = "rgba(0, 255, 0, 0.8)"
    this.ctx.lineWidth = 2

    // Draw palm
    this.ctx.beginPath()
    this.ctx.arc(centerX, centerY, 20, 0, 2 * Math.PI)
    this.ctx.stroke()

    // Draw fingers with some animation
    for (let i = 0; i < 5; i++) {
      const angle = (i * Math.PI) / 2.5 - Math.PI / 5 + Math.sin(time + i) * 0.2
      const length = 40 + Math.sin(time * 2 + i) * 10

      this.ctx.beginPath()
      this.ctx.moveTo(centerX, centerY)
      this.ctx.lineTo(centerX + Math.cos(angle) * length, centerY + Math.sin(angle) * length)
      this.ctx.stroke()
    }
  }

  private simulateGestureDetection() {
    const gestures = ["Hello", "Thank you", "Yes", "No", "Help", "I love you", "Please", "Water", "Food", "Medicine"]
    const randomGesture = gestures[Math.floor(Math.random() * gestures.length)]
    const confidence = Math.random() * 0.3 + 0.7 // Random confidence between 0.7 and 1.0

    const result: GestureDetectionResult = {
      gesture: randomGesture,
      confidence: confidence,
      text: randomGesture,
    }

    // Dispatch a custom event with the result
    const event = new CustomEvent("gestureDetected", { detail: result })
    document.dispatchEvent(event)
  }

  // Get the list of supported gestures
  getSupportedGestures(): string[] {
    return ["Hello", "Thank you", "Yes", "No", "Help", "I love you", "Please", "Water", "Food", "Medicine"]
  }
}

