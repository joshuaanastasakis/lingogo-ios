//
//  ConversationListView.swift
//  Lingogo
//

import SwiftUI

struct ConversationListView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var conversationService = ConversationService.shared
    @State private var conversations: [Conversation] = []
    @State private var isLoading = true
    @State private var showNewConversation = false

    var body: some View {
        VStack {
            if isLoading {
                ProgressView()
                    .padding(.top, 100)
            } else if conversations.isEmpty {
                emptyState
            } else {
                conversationList
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showNewConversation = true
                } label: {
                    Image(systemName: "plus.bubble.fill")
                }
            }
        }
        .sheet(isPresented: $showNewConversation) {
            NewConversationView { conversation in
                conversations.insert(conversation, at: 0)
            }
        }
        .task {
            await loadConversations()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("Start a Conversation")
                .font(.title2.bold())

            Text("Practice speaking with our AI tutor.\nGet instant feedback on pronunciation and grammar.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                showNewConversation = true
            } label: {
                Text("New Conversation")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
        }
        .padding()
    }

    private var conversationList: some View {
        List {
            ForEach(conversations) { conversation in
                NavigationLink(destination: ConversationView(conversation: conversation)) {
                    ConversationRow(conversation: conversation)
                }
            }
            .onDelete(perform: deleteConversation)
        }
        .listStyle(.plain)
    }

    private func loadConversations() async {
        isLoading = true

        guard let language = languageManager.selectedLanguage else {
            isLoading = false
            return
        }

        do {
            conversations = try await conversationService.fetchConversations(languageCode: language.code)
        } catch {
            print("Error loading conversations: \(error)")
        }

        isLoading = false
    }

    private func deleteConversation(at offsets: IndexSet) {
        for index in offsets {
            let conversation = conversations[index]
            Task {
                try? await conversationService.deleteConversation(conversationId: conversation.id)
            }
        }
        conversations.remove(atOffsets: offsets)
    }
}

struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: 12) {
            // Scenario icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: scenarioIcon)
                    .font(.title2)
                    .foregroundColor(.green)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(conversation.scenario ?? "Conversation")
                    .font(.headline)

                if let lastMessage = conversation.messages?.last {
                    Text(lastMessage.content)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                HStack {
                    Text(conversation.languageCode.uppercased())
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(4)

                    if let date = conversation.updatedAt {
                        Text(date, style: .relative)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private var scenarioIcon: String {
        switch conversation.scenario?.lowercased() {
        case "restaurant": return "fork.knife"
        case "shopping": return "cart.fill"
        case "hotel": return "bed.double.fill"
        case "airport": return "airplane"
        case "directions": return "map.fill"
        case "doctor": return "cross.case.fill"
        default: return "bubble.left.and.bubble.right.fill"
        }
    }
}

struct NewConversationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var languageManager: LanguageManager
    let onCreated: (Conversation) -> Void

    @State private var selectedScenario: String?
    @State private var isCreating = false

    let scenarios = [
        ("Restaurant", "Order food and drinks", "fork.knife"),
        ("Shopping", "Buy items at a store", "cart.fill"),
        ("Hotel", "Check in and make requests", "bed.double.fill"),
        ("Airport", "Navigate the airport", "airplane"),
        ("Directions", "Ask for and give directions", "map.fill"),
        ("Doctor", "Describe symptoms", "cross.case.fill"),
        ("Free Talk", "Open conversation", "bubble.left.and.bubble.right.fill")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Choose a scenario")
                        .font(.title2.bold())
                        .padding(.top)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(scenarios, id: \.0) { scenario in
                            ScenarioCard(
                                title: scenario.0,
                                description: scenario.1,
                                icon: scenario.2,
                                isSelected: selectedScenario == scenario.0
                            )
                            .onTapGesture {
                                selectedScenario = scenario.0
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("New Conversation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            await createConversation()
                        }
                    } label: {
                        if isCreating {
                            ProgressView()
                        } else {
                            Text("Start")
                        }
                    }
                    .disabled(selectedScenario == nil || isCreating)
                }
            }
        }
    }

    private func createConversation() async {
        guard let scenario = selectedScenario,
              let language = languageManager.selectedLanguage else { return }

        isCreating = true

        do {
            let conversation = try await ConversationService.shared.createConversation(
                languageCode: language.code,
                scenario: scenario
            )
            onCreated(conversation)
            dismiss()
        } catch {
            print("Error creating conversation: \(error)")
        }

        isCreating = false
    }
}

struct ScenarioCard: View {
    let title: String
    let description: String
    let icon: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(isSelected ? .white : .green)

            Text(title)
                .font(.headline)
                .foregroundColor(isSelected ? .white : .primary)

            Text(description)
                .font(.caption)
                .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(isSelected ? Color.green : Color(.systemGray6))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.green : Color.clear, lineWidth: 2)
        )
    }
}

struct ConversationView: View {
    let conversation: Conversation

    @Environment(\.dismiss) var dismiss
    @StateObject private var conversationService = ConversationService.shared
    @StateObject private var audioService = AudioService.shared

    @State private var messages: [ConversationMessage] = []
    @State private var inputText = ""
    @State private var isLoading = false
    @State private var isRecording = false

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }

                        if isLoading {
                            HStack {
                                ProgressView()
                                Text("Thinking...")
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) { _, _ in
                    if let lastMessage = messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Input area
            HStack(spacing: 12) {
                // Voice input
                Button {
                    toggleRecording()
                } label: {
                    Image(systemName: isRecording ? "stop.circle.fill" : "mic.circle.fill")
                        .font(.title)
                        .foregroundColor(isRecording ? .red : .green)
                }

                // Text input
                TextField("Type a message...", text: $inputText)
                    .textFieldStyle(.roundedBorder)

                // Send button
                Button {
                    Task {
                        await sendMessage()
                    }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                        .foregroundColor(inputText.isEmpty ? .gray : .green)
                }
                .disabled(inputText.isEmpty || isLoading)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationTitle(conversation.scenario ?? "Conversation")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            messages = conversation.messages ?? []
        }
    }

    private func sendMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        inputText = ""
        isLoading = true

        // Add user message
        let userMessage = ConversationMessage(
            id: UUID().uuidString,
            conversationId: conversation.id,
            role: "user",
            content: text,
            createdAt: Date()
        )
        messages.append(userMessage)

        do {
            let response = try await conversationService.sendMessage(
                conversationId: conversation.id,
                content: text
            )

            // Add assistant message
            let assistantMessage = ConversationMessage(
                id: UUID().uuidString,
                conversationId: conversation.id,
                role: "assistant",
                content: response.content,
                feedback: response.feedback,
                createdAt: Date()
            )
            messages.append(assistantMessage)

            // Speak the response
            audioService.speak(text: response.content, language: conversation.languageCode)
        } catch {
            print("Error sending message: \(error)")
        }

        isLoading = false
    }

    private func toggleRecording() {
        if isRecording {
            audioService.stopRecording()
            // Get transcription
            Task {
                if let transcription = await audioService.getTranscription(language: conversation.languageCode) {
                    inputText = transcription
                }
            }
        } else {
            audioService.startRecording()
        }
        isRecording.toggle()
    }
}

struct MessageBubble: View {
    let message: ConversationMessage

    var isUser: Bool {
        message.role == "user"
    }

    var body: some View {
        HStack {
            if isUser { Spacer() }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 8) {
                Text(message.content)
                    .padding()
                    .background(isUser ? Color.green : Color(.systemGray5))
                    .foregroundColor(isUser ? .white : .primary)
                    .cornerRadius(16)

                if let feedback = message.feedback, !feedback.isEmpty {
                    Text(feedback)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                }
            }
            .frame(maxWidth: 280, alignment: isUser ? .trailing : .leading)

            if !isUser { Spacer() }
        }
    }
}

#Preview {
    NavigationStack {
        ConversationListView()
            .environmentObject(LanguageManager.shared)
    }
}
