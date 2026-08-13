"use client"

import { useEffect } from "react"
import { getGestureDetector } from "@/lib/gesture-detection-factory"
import { speechService } from "@/lib/speech-service"
import { chatService } from "@/lib/chat-service"

export default function ClientScripts() {
  useEffect(() => {
    // Initialize speech recognition
    const startListeningButton = document.getElementById("start-listening")
    const stopListeningButton = document.getElementById("stop-listening")
    const speechToTextResultElement = document.getElementById("speech-to-text-result")
    const speakTextButton = document.getElementById("speak-text")
    const textToSpeechInput = document.getElementById("text-to-speech-input") as HTMLTextAreaElement

    if (startListeningButton && stopListeningButton) {
      startListeningButton.addEventListener("click", () => {
        speechService.startListening()
        if (startListeningButton instanceof HTMLButtonElement) {
          startListeningButton.disabled = true
        }
        if (stopListeningButton instanceof HTMLButtonElement) {
          stopListeningButton.disabled = false
        }
      })

      stopListeningButton.addEventListener("click", () => {
        speechService.stopListening()
        if (startListeningButton instanceof HTMLButtonElement) {
          startListeningButton.disabled = false
        }
        if (stopListeningButton instanceof HTMLButtonElement) {
          stopListeningButton.disabled = true
        }
      })
    }

    // Listen for speech recognition events
    document.addEventListener("speechRecognized", (event: any) => {
      const { text, confidence, isFinal } = event.detail

      if (speechToTextResultElement) {
        if (isFinal) {
          speechToTextResultElement.textContent = text
        } else {
          speechToTextResultElement.textContent = `${text} (processing...)`
        }
      }
    })

    // Initialize text-to-speech
    if (speakTextButton && textToSpeechInput) {
      speakTextButton.addEventListener("click", () => {
        const text = textToSpeechInput.value
        if (text) {
          // Get the selected voice type from settings
          const voiceTypeSelect = document.getElementById("voiceType") as HTMLSelectElement
          const voiceType = voiceTypeSelect ? voiceTypeSelect.value : "female"

          speechService.speak(text, voiceType)
        }
      })
    }

    // Initialize chat interface
    const chatInput = document.getElementById("chat-input") as HTMLInputElement
    const sendMessageButton = document.getElementById("send-message")
    const chatMessagesElement = document.getElementById("chat-messages")

    if (sendMessageButton && chatInput && chatMessagesElement) {
      sendMessageButton.addEventListener("click", async () => {
        const text = chatInput.value.trim()
        if (text) {
          // Add user message to UI
          const userMessageElement = document.createElement("div")
          userMessageElement.className = "flex gap-2 mb-4 justify-end"
          userMessageElement.innerHTML = `
            <div class="bg-primary rounded-lg p-3 max-w-[80%] text-primary-foreground">
              <p class="text-sm font-medium">You</p>
              <p>${text}</p>
            </div>
          `
          chatMessagesElement.appendChild(userMessageElement)

          // Clear input
          chatInput.value = ""

          // Send message and get response
          const response = await chatService.sendMessage(text)

          // Add AI response to UI
          const aiMessageElement = document.createElement("div")
          aiMessageElement.className = "flex gap-2 mb-4"
          aiMessageElement.innerHTML = `
            <div class="bg-primary/10 rounded-lg p-3 max-w-[80%]">
              <p class="text-sm font-medium">AI Assistant</p>
              <p>${response.text}</p>
            </div>
          `
          chatMessagesElement.appendChild(aiMessageElement)

          // Scroll to bottom
          chatMessagesElement.scrollTop = chatMessagesElement.scrollHeight

          // Speak the response
          speechService.speak(response.text)
        }
      })

      // Allow sending messages with Enter key
      chatInput.addEventListener("keydown", (event) => {
        if (event.key === "Enter" && !event.shiftKey) {
          event.preventDefault()
          sendMessageButton.click()
        }
      })
    }

    // Initialize dark mode toggle
    const darkModeToggle = document.getElementById("darkMode") as HTMLInputElement
    if (darkModeToggle) {
      // Check system preference
      if (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) {
        darkModeToggle.checked = true
        document.documentElement.classList.add("dark")
      }

      darkModeToggle.addEventListener("change", () => {
        if (darkModeToggle.checked) {
          document.documentElement.classList.add("dark")
        } else {
          document.documentElement.classList.remove("dark")
        }
      })
    }

    return () => {
      // Cleanup
      async function cleanup() {
        const detector = await getGestureDetector()
        detector.stopCamera()
        speechService.stopListening()
      }
      cleanup()
    }
  }, [])

  return null
}

