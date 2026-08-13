export interface SpeechToTextResult {
  text: string
  confidence: number
}

declare var webkitSpeechRecognition: any
declare var SpeechRecognition: any

export class SpeechService {
  private recognition: any | null = null
  private synthesis: SpeechSynthesis
  private isListening = false

  constructor() {
    // Initialize speech synthesis
    this.synthesis = window.speechSynthesis

    // Initialize speech recognition if available
    if ("SpeechRecognition" in window || "webkitSpeechRecognition" in window) {
      const SpeechRecognitionAPI = window.SpeechRecognition || webkitSpeechRecognition
      this.recognition = new SpeechRecognitionAPI()
      this.recognition.continuous = true
      this.recognition.interimResults = true

      this.recognition.onresult = (event) => {
        const result = event.results[event.results.length - 1]
        const text = result[0].transcript
        const confidence = result[0].confidence

        // Dispatch a custom event with the result
        const customEvent = new CustomEvent("speechRecognized", {
          detail: { text, confidence, isFinal: result.isFinal },
        })
        document.dispatchEvent(customEvent)
      }

      this.recognition.onerror = (event) => {
        console.error("Speech recognition error:", event.error)
        this.isListening = false
      }
    }
  }

  startListening() {
    if (this.recognition && !this.isListening) {
      try {
        this.recognition.start()
        this.isListening = true
      } catch (error) {
        console.error("Error starting speech recognition:", error)
      }
    }
  }

  stopListening() {
    if (this.recognition && this.isListening) {
      try {
        this.recognition.stop()
        this.isListening = false
      } catch (error) {
        console.error("Error stopping speech recognition:", error)
      }
    }
  }

  speak(text: string, voiceType = "female") {
    if (!this.synthesis) return

    // Cancel any ongoing speech
    this.synthesis.cancel()

    const utterance = new SpeechSynthesisUtterance(text)

    // Get available voices
    const voices = this.synthesis.getVoices()

    // Select a voice based on the voiceType
    if (voices.length > 0) {
      let selectedVoice

      switch (voiceType) {
        case "male":
          selectedVoice = voices.find((voice) => voice.name.includes("Male"))
          break
        case "female":
          selectedVoice = voices.find((voice) => voice.name.includes("Female"))
          break
        default:
          selectedVoice = voices[0]
      }

      if (selectedVoice) {
        utterance.voice = selectedVoice
      }
    }

    // Speak the text
    this.synthesis.speak(utterance)
  }

  isSupported() {
    return !!this.recognition
  }
}

export const speechService = new SpeechService()

