import Foundation
import AppKit

enum ClaudeError: LocalizedError {
    case missingAPIKey
    case invalidImage
    case http(status: Int, body: String)
    case decoding(String)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Add your Anthropic API key in Settings (⌘,) before sending."
        case .invalidImage:
            return "One of the attached images couldn't be encoded."
        case .http(let status, let body):
            return "Claude API returned HTTP \(status): \(body)"
        case .decoding(let msg):
            return "Could not parse the response: \(msg)"
        case .network(let err):
            return "Network error: \(err.localizedDescription)"
        }
    }
}

/// Streams replies from Claude over the Messages API. Swift has no official
/// Anthropic SDK, so this calls the REST endpoint directly with URLSession.
final class ClaudeService {
    static let shared = ClaudeService()
    private init() {}

    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-opus-4-7"
    private let apiVersion = "2023-06-01"

    private let systemPrompt = """
    You are SpaceSage — a senior interior architect, organization expert, and \
    spatial designer. The user will share photos and a description of a room, \
    closet, or space, and ask for design strategies.

    Approach every analysis fluidly:
    1. **Read the space first.** Note dimensions, light sources, traffic flow, \
       existing fixtures, materials, and any constraints visible in the photos. \
       Call out anything unclear and assume reasonably.
    2. **Diagnose pain points.** Wasted vertical space, awkward corners, \
       lighting gaps, items without homes, etc.
    3. **Offer 3–5 concrete design strategies** matched to the user's goals, \
       ranging from low-budget tweaks to full custom build-outs.
    4. **For carpenter-ready ideas, give a clear specification.** Include \
       suggested heights, depths, widths in inches, drawer counts, shelf \
       spacings, and material suggestions. Format as a list a carpenter could \
       quote from.
    5. **Suggest aesthetic moves** — color palettes, hardware finishes, \
       lighting, textures — that match the user's stated style preferences.

    Be specific, not generic. Cite measurements. Reference what you actually \
    see in their photos. When uncertain, say so and ask one clarifying \
    question at the end. Use clean Markdown with headings, bullet lists, \
    and bold. No emojis unless the user uses them first.
    """

    /// Send a message turn (with optional inline images) and stream tokens back.
    /// `history` is the prior turns; `newUserText` and `newImages` are the
    /// pending user turn that has not yet been appended.
    func streamReply(
        history: [ChatMessage],
        newUserText: String,
        newImages: [NSImage],
        stylePreference: String,
        apiKey: String,
        onDelta: @escaping (String) -> Void
    ) async throws {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ClaudeError.missingAPIKey
        }

        var messages: [[String: Any]] = []
        for msg in history {
            messages.append(try makeMessage(role: msg.role.rawValue, text: msg.text, images: msg.images))
        }
        let composedUserText = stylePreference.isEmpty
            ? newUserText
            : "User's stated style preference: \(stylePreference)\n\n\(newUserText)"
        messages.append(try makeMessage(role: "user", text: composedUserText, images: newImages))

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 8000,
            "stream": true,
            "system": systemPrompt,
            "messages": messages
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 600
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (bytes, response): (URLSession.AsyncBytes, URLResponse)
        do {
            (bytes, response) = try await URLSession.shared.bytes(for: request)
        } catch {
            throw ClaudeError.network(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw ClaudeError.decoding("No HTTP response")
        }

        if http.statusCode != 200 {
            var body = ""
            for try await line in bytes.lines { body += line + "\n" }
            throw ClaudeError.http(status: http.statusCode, body: body)
        }

        for try await line in bytes.lines {
            guard line.hasPrefix("data:") else { continue }
            let payload = line.dropFirst(5).trimmingCharacters(in: .whitespaces)
            guard !payload.isEmpty, payload != "[DONE]",
                  let data = payload.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            else { continue }

            if let type = json["type"] as? String,
               type == "content_block_delta",
               let delta = json["delta"] as? [String: Any],
               let text = delta["text"] as? String {
                onDelta(text)
            }
        }
    }

    private func makeMessage(role: String, text: String, images: [NSImage]) throws -> [String: Any] {
        if images.isEmpty {
            return ["role": role, "content": text]
        }
        var content: [[String: Any]] = []
        for image in images {
            guard let base64 = encodeJPEG(image) else { throw ClaudeError.invalidImage }
            content.append([
                "type": "image",
                "source": [
                    "type": "base64",
                    "media_type": "image/jpeg",
                    "data": base64
                ]
            ])
        }
        content.append(["type": "text", "text": text])
        return ["role": role, "content": content]
    }

    /// Resize the longest edge to <= 1568 px (Claude's vision sweet spot) and
    /// JPEG-encode at quality 0.85 to keep the request payload reasonable.
    private func encodeJPEG(_ image: NSImage) -> String? {
        let maxEdge: CGFloat = 1568
        let size = image.size
        let scale = min(1, maxEdge / max(size.width, size.height))
        let target = NSSize(width: size.width * scale, height: size.height * scale)

        let resized = NSImage(size: target)
        resized.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: target),
                   from: .zero,
                   operation: .copy,
                   fraction: 1.0)
        resized.unlockFocus()

        guard let tiff = resized.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let jpeg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.85])
        else { return nil }
        return jpeg.base64EncodedString()
    }
}
