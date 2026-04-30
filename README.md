# SpaceSage — AI-powered Space & Room Designer for macOS

A native macOS app that analyzes photos of your room, closet, laundry room, or whole-house layout and returns concrete design strategies — including carpenter-ready specifications for shelves and drawers.

Built in **Swift / SwiftUI** for **Xcode** on **MacBook**, powered by **Claude Opus 4.7** (Anthropic's most capable vision model).

---

## What it does

- Upload one or more real photos of any space.
- Pick the space type (walk-in closet, laundry room, pantry, mudroom, kitchen, bedroom, whole-house layout, etc.).
- Pick what you want help with (maximize storage, plan shelving for a carpenter, organization flow, aesthetic refresh, full redesign…).
- Optionally enter dimensions and notes.
- Press **Get design strategies** → SpaceSage streams back a fluid analysis: pain points, 3–5 strategies ranging from low-budget to custom build-out, and carpenter-ready measurements (heights, depths, widths in inches, drawer counts, shelf spacings, materials).
- Continue the conversation — ask follow-ups, attach more photos, request alternate styles, refine specs.

The system prompt is tuned to behave like a senior interior architect + organization expert. It's deliberately more domain-focused and structured than a generic chat with Claude or ChatGPT.

---

## What you need

1. A Mac running **macOS 14 (Sonoma) or newer**.
2. **Xcode 15 or newer** — free from the Mac App Store.
3. An **Anthropic API key** — sign up at https://console.anthropic.com → **API Keys** → **Create Key**. Add a small amount of credit ($5 is plenty to start).

---

## Step-by-step: build and run the app

You don't need any prior app-development experience. Follow these steps in order.

### 1. Install Xcode

Open the Mac App Store, search "Xcode", install it. First launch may take a few minutes to install components — let it finish.

### 2. Create a new Xcode project

1. Open **Xcode**.
2. Choose **File → New → Project…** (or hit `⌘ + Shift + N`).
3. At the top, click the **macOS** tab.
4. Choose **App** and click **Next**.
5. Fill in the form:
   - **Product Name:** `SpaceSage`
   - **Team:** your personal team (sign in with your Apple ID if asked).
   - **Organization Identifier:** something like `com.yourname` (any reverse-domain string).
   - **Interface:** **SwiftUI**
   - **Language:** **Swift**
   - **Storage:** **None**
   - Leave **Include Tests** unchecked.
6. Click **Next**, pick a location to save the project (Desktop is fine), click **Create**.

Xcode opens your new project. You'll see a left sidebar (the Project Navigator) with a `SpaceSage` folder already containing two files: `SpaceSageApp.swift` and `ContentView.swift`.

### 3. Delete the placeholder files

In the Project Navigator (left sidebar):
- Click `ContentView.swift`, press **Delete**, choose **Move to Trash**.
- Click `SpaceSageApp.swift`, press **Delete**, choose **Move to Trash**.

(You'll replace them with the ones from this repo.)

### 4. Create the folder groups

You're going to mirror the folder layout from this repo. In Xcode, right-click the `SpaceSage` folder in the sidebar → **New Group** for each of the following:

- `App`
- `Models`
- `Services`
- `ViewModels`
- `Views`

You should now have five empty groups under `SpaceSage`.

### 5. Add the Swift files

For each file in this repo's `SpaceSage/` directory, do this:

1. Open the file in this repo (e.g. `SpaceSage/App/SpaceSageApp.swift`).
2. Copy its entire contents.
3. In Xcode, right-click the matching group (`App`) → **New File…** → **Swift File** → name it the same way (`SpaceSageApp`) → **Create**.
4. Replace the empty file's contents with the copied code.

Files to add (path → group in Xcode):

| Repo path                                       | Xcode group   |
|-------------------------------------------------|---------------|
| `SpaceSage/App/SpaceSageApp.swift`              | `App`         |
| `SpaceSage/App/AppSettings.swift`               | `App`         |
| `SpaceSage/Models/ChatModels.swift`             | `Models`      |
| `SpaceSage/Services/ClaudeService.swift`        | `Services`    |
| `SpaceSage/Services/KeychainService.swift`      | `Services`    |
| `SpaceSage/ViewModels/ChatViewModel.swift`      | `ViewModels`  |
| `SpaceSage/Views/ContentView.swift`             | `Views`       |
| `SpaceSage/Views/OnboardingView.swift`          | `Views`       |
| `SpaceSage/Views/BriefView.swift`               | `Views`       |
| `SpaceSage/Views/ChatView.swift`                | `Views`       |
| `SpaceSage/Views/MessageBubbleView.swift`       | `Views`       |
| `SpaceSage/Views/SettingsView.swift`            | `Views`       |

After adding each file, Xcode should show 12 Swift files total under your five groups.

### 6. Allow outgoing network connections

Sandboxed Mac apps need permission to make network requests.

1. Click the blue **SpaceSage** icon at the very top of the Project Navigator.
2. Pick the **SpaceSage** target in the middle pane.
3. Click the **Signing & Capabilities** tab at the top.
4. You should see a default **App Sandbox** capability. Inside it, find the **Network** section and tick **Outgoing Connections (Client)**.

(If App Sandbox isn't there, click **+ Capability** and add it, then enable Outgoing Connections.)

### 7. Build and run

Press the **▶ Run** button in the top-left of Xcode (or `⌘ + R`).

The first build takes ~30 seconds. The SpaceSage window opens into a built-in **first-run walkthrough** that walks you through:

1. A short welcome
2. How to get an Anthropic API key (with a button that opens the console)
3. Pasting the key (it's stored in the macOS Keychain — never written to disk)
4. An optional style preference (e.g. *"warm woods, matte black hardware, calm and uncluttered"*)

After you finish the walkthrough, you're ready to design. You can change settings any time with `⌘,`.

---

## Using SpaceSage

1. Pick a space type (walk-in closet, laundry room, etc.).
2. Pick one or more goals (e.g. *plan shelving for a carpenter* + *maximize storage*).
3. Click **Add photos** and pick one or more real photos of the space.
4. Optionally enter dimensions ("8 ft wide × 6 ft deep × 9 ft tall") and notes (budget, items to store, things photos don't show).
5. Click **Get design strategies**.
6. The reply streams in. When it finishes, you can:
   - **Copy** the response.
   - Send a **follow-up** (e.g. *"give me alternative shelf heights for tall boots"* or *"redesign assuming I move the door to the other wall"*).
   - **Attach more photos** mid-conversation.
7. Click **+** in the toolbar to start a new design session.

---

## Sharing the app with friends (no Xcode required for them)

Once you've got SpaceSage running, you can hand a `.app` bundle to friends so they don't have to install Xcode. They'll still need their own Anthropic API key — accounts and credits are per-user, but the per-session cost is pennies.

### Build a shareable .app

1. In Xcode, choose your build scheme: top bar → **SpaceSage > My Mac**.
2. Menu bar → **Product → Archive**. Wait ~30 seconds for the archive to build.
3. The **Organizer** window opens with your archive selected.
4. Click **Distribute App**.
5. Choose **Custom**, click **Next**.
6. Choose **Copy App**, click **Next**.
7. Pick a folder to save to. Xcode produces a `SpaceSage.app` bundle inside.
8. Right-click the folder → **Compress** to make a `.zip`. Send that to your friend.

### What your friend does

1. Unzip the file. Drag `SpaceSage.app` into `/Applications`.
2. The first time they open it, macOS Gatekeeper will warn *"Apple cannot verify…"* — this is normal because it's not signed by a paid Apple Developer account. They should:
   - **Right-click** the app → **Open** → click **Open** in the dialog.
   - macOS remembers this choice. Future launches work normally with a double-click.
3. The same first-run walkthrough appears. They sign up at console.anthropic.com, paste their own key, and go.

If you later want a friction-free experience (no Gatekeeper warning, signed and notarized), that requires a paid Apple Developer Program membership ($99/year). Skip it for now — the right-click-Open trick is fine for a few users.

---

## How it works (under the hood)

- The Claude API has no official Swift SDK, so `ClaudeService.swift` calls `https://api.anthropic.com/v1/messages` directly with `URLSession.bytes(for:)`, parsing Server-Sent Events line-by-line.
- Images are resized to a 1568 px long edge (Claude's vision sweet spot) and JPEG-encoded at 0.85 quality before being base64'd into `image` content blocks. This keeps requests fast without hurting analysis quality.
- The streaming reply is appended to the assistant message in real time so you see tokens arrive as they're generated.
- The system prompt is in `ClaudeService.swift` — tweak it to change personality/voice (e.g. add a budget awareness, switch to metric, demand a final summary, etc.).

---

## Troubleshooting

| Problem                                                         | Fix                                                                                                                   |
|-----------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------|
| `Add your Anthropic API key in Settings`                        | Finish the first-run walkthrough, or open ⌘, → paste your key.                                                          |
| `HTTP 401`                                                      | Key is wrong or revoked. Generate a new one at console.anthropic.com.                                                  |
| `HTTP 429`                                                      | Rate-limited. Wait a moment and retry, or top up credits.                                                              |
| Network errors / nothing comes back                             | Check that **Outgoing Connections (Client)** is ticked under **Signing & Capabilities → App Sandbox**.                  |
| Photos don't show                                               | Make sure you picked image files (JPEG, PNG, HEIC, etc.). HEIC works on macOS automatically.                           |
| Build fails with `Cannot find type 'NSImage' in scope`          | You're targeting iOS, not macOS. New Project → macOS → App.                                                            |

---

## Where to take it next

Easy edits you can make once it's running:

- **Voice input:** add `SpeechFramework` to dictate the brief.
- **Save sessions:** persist `ChatMessage[]` to disk via `Codable` + `FileManager`.
- **Export to PDF:** add a "Send to carpenter" button that prints the assistant response to a styled PDF.
- **Web search:** add the `web_search_20260209` server tool to the API call so SpaceSage can pull current product links (IKEA, Container Store, hardware finishes, etc.).
- **Multi-room mode:** allow tagging photos by room and have SpaceSage propose a whole-home plan.
- **Switch model on the fly:** swap `claude-opus-4-7` for `claude-sonnet-4-6` in `ClaudeService.swift` for ~5× cheaper, slightly less detailed output.

---

## Costs

Claude Opus 4.7 is currently $5 per million input tokens and $25 per million output tokens. A typical SpaceSage turn (3 photos + a few paragraphs in, a long detailed response out) lands around $0.05–$0.15. $5 in credits will cover dozens of design sessions.
