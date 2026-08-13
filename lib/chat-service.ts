export interface Message {
  id: string
  sender: "user" | "ai"
  text: string
  timestamp: Date
}

export class ChatService {
  private messages: Message[] = []
  private apiEndpoint = "/api/chat" // This would point to your backend API

  constructor() {
    // Initialize with a welcome message
    this.messages.push({
      id: this.generateId(),
      sender: "ai",
      text: "Hello! I'm your Handifier assistant. How can I help you today?",
      timestamp: new Date(),
    })
  }

  getMessages(): Message[] {
    return [...this.messages]
  }

  async sendMessage(text: string): Promise<Message> {
    // Add user message to the list
    const userMessage: Message = {
      id: this.generateId(),
      sender: "user",
      text,
      timestamp: new Date(),
    }

    this.messages.push(userMessage)

    // In a real implementation, we would send the message to the backend
    // and get a response from the AI
    try {
      // Simulate API call
      const aiResponse = await this.simulateApiCall(text)

      // Add AI response to the list
      const aiMessage: Message = {
        id: this.generateId(),
        sender: "ai",
        text: aiResponse,
        timestamp: new Date(),
      }

      this.messages.push(aiMessage)

      return aiMessage
    } catch (error) {
      console.error("Error sending message:", error)

      // Add error message
      const errorMessage: Message = {
        id: this.generateId(),
        sender: "ai",
        text: "Sorry, I encountered an error. Please try again.",
        timestamp: new Date(),
      }

      this.messages.push(errorMessage)

      return errorMessage
    }
  }

  private async simulateApiCall(text: string): Promise<string> {
    // This is a placeholder for the actual API call
    return new Promise((resolve) => {
      setTimeout(() => {
        // Simple responses based on keywords
        if (text.toLowerCase().includes("hello") || text.toLowerCase().includes("hi")) {
          resolve("Hello there! How can I assist you today?")
        } else if (text.toLowerCase().includes("help")) {
          resolve(
            "I can help you with gesture recognition, speech conversion, and answering questions. What would you like to do?",
          )
        } else if (text.toLowerCase().includes("thank")) {
          resolve("You're welcome! Is there anything else I can help with?")
        } else {
          resolve('I understand you said: "' + text + '". How can I help with that?')
        }
      }, 1000)
    })
  }

  private generateId(): string {
    return Math.random().toString(36).substring(2, 15)
  }
}

export const chatService = new ChatService()

