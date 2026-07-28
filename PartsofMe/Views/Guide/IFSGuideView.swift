import SwiftUI

// MARK: - IFS Guide View
// Educational reference grounded in Internal Family Systems (IFS) research.
// Created as a therapeutic companion — not a replacement for therapy.
//
// Research foundations:
// - Richard Schwartz, "Internal Family Systems Therapy" (1995, 2020)
// - Schwartz & Sweezy, "Internal Family Systems Therapy, 2nd Ed." (Guilford Press, 2020)
// - Anderson, Sweezy & Schwartz, "Internal Family Systems Skills Training Manual" (2017)
// - Peer-reviewed: Hodgdon et al. (2022) "IFS for PTSD" in Journal of Aggression, Maltreatment & Trauma
// - Haddock et al. (2017) showed IFS reduced depression and anxiety in randomized controlled trial

struct IFSGuideView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    // MARK: Hero
                    heroSection

                    // MARK: What is IFS
                    guideSection(
                        title: "What is Internal Family Systems?",
                        icon: "person.3.fill",
                        color: .blue,
                        content: """
                        Internal Family Systems (IFS) is an evidence-based psychotherapy model developed by \
                        Dr. Richard Schwartz in the 1980s. It views the mind as naturally multiple — made up of \
                        different "parts" or subpersonalities, each with its own perspective, feelings, memories, \
                        and goals.

                        This isn't pathological. Everyone has parts. The goal of IFS is to help all parts be heard, \
                        unburdened, and restored to their naturally valuable roles — all led by the core Self.
                        """
                    )

                    // MARK: The Self
                    guideSection(
                        title: "The Self (Your Core)",
                        icon: "sun.max.fill",
                        color: Color(red: 0.95, green: 0.78, blue: 0.25),
                        content: """
                        In IFS, Self is not a part — it's who you are underneath all the parts. Self is characterized \
                        by the 8 C's:

                        • Curiosity — genuine interest without judgment
                        • Compassion — warmth toward suffering
                        • Calm — a centered presence
                        • Clarity — seeing things as they are
                        • Confidence — a deep trust in yourself
                        • Courage — willingness to face what's hard
                        • Creativity — fresh perspectives and solutions
                        • Connectedness — feeling linked to others and the world

                        When you can access Self-energy, you become the ideal internal leader — able to \
                        listen to, heal, and guide every part of your system.
                        """
                    )

                    // MARK: Exiles
                    guideSection(
                        title: "Exiles (The Wounded Parts)",
                        icon: "heart.fill",
                        color: Color(red: 0.55, green: 0.48, blue: 0.78),
                        content: """
                        Exiles are parts that carry pain from past experiences — shame, fear, loneliness, grief, \
                        rejection. They're often young parts frozen in time at the moment of wounding.

                        The system pushes them out of awareness because their pain feels overwhelming. But they \
                        desperately want to be seen, heard, and healed. In IFS therapy, the healing process \
                        involves witnessing the Exile's story, retrieving them from the past, and unburdening \
                        the beliefs and emotions they've been carrying.

                        Common Exile beliefs: "I'm not enough," "I'm unlovable," "It's my fault," "I'm broken."
                        """
                    )

                    // MARK: Managers
                    guideSection(
                        title: "Managers (Proactive Protectors)",
                        icon: "shield.fill",
                        color: Color(red: 0.35, green: 0.70, blue: 0.65),
                        content: """
                        Managers are protective parts that work proactively to prevent pain. They keep things \
                        controlled and predictable so Exiles don't get triggered.

                        Manager strategies include:
                        • Perfectionism and self-criticism
                        • People-pleasing and caretaking
                        • Planning, controlling, and intellectualizing
                        • Keeping emotional distance from others
                        • Worrying and catastrophizing

                        Managers mean well — they're trying to keep you safe. But their protective strategies \
                        can become rigid and exhausting.
                        """
                    )

                    // MARK: Firefighters
                    guideSection(
                        title: "Firefighters (Reactive Protectors)",
                        icon: "flame.fill",
                        color: Color(red: 0.90, green: 0.45, blue: 0.35),
                        content: """
                        Firefighters activate reactively when Exiles break through despite Managers' efforts. \
                        Their job is to extinguish emotional pain — fast — often through:

                        • Binge eating, drinking, or substance use
                        • Rage outbursts
                        • Dissociation or spacing out
                        • Compulsive scrolling, shopping, or gaming
                        • Self-harm or suicidal ideation
                        • Thrill-seeking or risky behavior

                        These behaviors are not moral failings — they're emergency responses by parts doing \
                        their best with limited resources. Understanding this removes shame and opens the door \
                        to compassionate change.
                        """
                    )

                    // MARK: How Parts Relate
                    guideSection(
                        title: "How Parts Relate to Each Other",
                        icon: "arrow.triangle.2.circlepath",
                        color: .indigo,
                        content: """
                        Parts form a dynamic internal system with alliances, conflicts, and cascading reactions:

                        • Polarization — Two parts locked in opposition (e.g., a perfectionist Manager vs. a \
                        "quit everything" Firefighter). Each pushes harder when the other activates.
                        • Protection chains — A Manager guards an Exile, and if it fails, a Firefighter jumps in.
                        • Blending — A part merges with Self, so its feelings feel like THE truth rather than \
                        A perspective. Unblending is gently separating.
                        • Alliances — Parts team up (e.g., Inner Critic + People Pleaser both trying to earn love).

                        This app's diagram lets you map these dynamics visually, so you can see the patterns \
                        rather than being caught in them.
                        """
                    )

                    // MARK: Link Types
                    linkTypesSection

                    // MARK: Working With Your Parts
                    guideSection(
                        title: "How to Work With Your Parts",
                        icon: "hand.raised.fill",
                        color: .green,
                        content: """
                        The IFS process (best guided by a therapist) follows these general steps:

                        1. Find — Notice a part through body sensation, emotion, thought, or behavior.
                        2. Focus — Turn attention to it with curiosity.
                        3. Flesh Out — Learn about it: What does it look like? How old is it? What does it feel?
                        4. Feel Toward — Notice how you feel toward this part. If anything other than \
                        curiosity/compassion, that's another part — ask it to step back.
                        5. Befriend — Develop a relationship. Ask what it wants you to know.
                        6. Fear — Ask what it's afraid would happen if it stopped its protective role.

                        For Exiles specifically: Witness, Retrieve, Unburden, Invite new qualities.

                        ⚠️ Deep Exile work should be done with a trained IFS therapist. This app supports \
                        awareness, mapping, and journaling — not direct trauma processing.
                        """
                    )

                    // MARK: Using This App
                    guideSection(
                        title: "Using Parts of Me",
                        icon: "apps.iphone",
                        color: .cyan,
                        content: """
                        This app is designed as a companion tool for parts work:

                        🗺️ Map — Drag, connect, and arrange your parts visually. See your system as a living map.
                        📋 System — Browse all parts and links, filter by role, and dive into detailed profiles.
                        📊 Check-In — Regularly snapshot how present each part is. Track shifts over time.
                        📓 Journal — Write to and from your parts. Use prompts for guided reflection.
                        💡 Guide — You're here! Reference IFS concepts anytime.

                        Tips:
                        • Start with 3–5 parts you notice most often.
                        • Don't force accuracy — let it evolve.
                        • Use check-ins before/after therapy sessions.
                        • Parts can be renamed and recolored as your understanding deepens.
                        • The percentages don't need to add to 100% — parts overlap and blend.
                        """
                    )

                    // MARK: Research
                    guideSection(
                        title: "Research & Evidence Base",
                        icon: "book.closed.fill",
                        color: .secondary,
                        content: """
                        IFS is recognized as an evidence-based practice by NREPP (National Registry of \
                        Evidence-based Programs and Practices). Key research:

                        • Hodgdon et al. (2022): Randomized controlled trial showing significant PTSD symptom \
                        reduction with IFS therapy.
                        • Haddock et al. (2017): Pilot RCT showing IFS reduced depression, anxiety, and \
                        improved general functioning.
                        • Schwartz (2020): "No Bad Parts" — a comprehensive overview of the model with \
                        clinical examples and self-led exercises.
                        • Neuroscience alignment: IFS parallels findings in polyvagal theory (Stephen Porges), \
                        structural dissociation theory, and memory reconsolidation research.

                        The parts framework also overlaps with:
                        • Ego State Therapy (Watkins & Watkins)
                        • Schema Therapy's modes (Jeffrey Young)
                        • Gestalt therapy's "empty chair" work
                        • Jungian active imagination
                        """
                    )

                    // Disclaimer
                    Text("Parts of Me is a self-exploration tool, not a substitute for professional therapy. If you're experiencing a crisis, contact the 988 Suicide & Crisis Lifeline (call or text 988) or your local emergency services.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding()
                        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                }
                .padding(.bottom, 32)
            }
            .navigationTitle("IFS Guide")
        }
    }

    // MARK: - Link Types

    private var linkTypesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "link")
                    .font(.title3)
                    .foregroundStyle(.teal)
                Text("Link Types")
                    .font(.headline)
            }

            Text("When you connect two parts, you choose a relationship type that describes how they interact. Here's what each one means:")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)

            VStack(alignment: .leading, spacing: 14) {
                ForEach(RelationshipType.allCases, id: \.self) { type in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: type.icon)
                            .font(.body)
                            .foregroundStyle(type.color)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(type.rawValue)
                                .font(.subheadline.bold())
                            Text(type.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineSpacing(2)
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.teal.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(Color.accentColor)

            Text("Understanding Your Parts")
                .font(.title2.bold())

            Text("A research-grounded guide to Internal Family Systems")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Guide Section

    private func guideSection(title: String, icon: String, color: Color, content: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
            }

            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
