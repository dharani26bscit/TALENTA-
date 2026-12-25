import '../models/app_notification.dart';
import '../models/chat_message.dart';
import '../models/showcase_comment.dart';
import '../models/showcase_post.dart';
import '../models/skill_request.dart';
import '../models/student_profile.dart';
import '../models/talent_category.dart';
import '../models/talent_event.dart';

class SeedData {
  SeedData._();

  static const String currentUserId = 'me';

  static StudentProfile get defaultCurrentUser => const StudentProfile(
    id: currentUserId,
    name: 'Dharani K',
    headline: 'Mobile Builder & Creative Technologist',
    department: 'B.Sc Information Technology',
    year: '3rd Year',
    bio:
        'Crafting thoughtful Flutter experiences, exploring design systems, and collaborating with fellow campus creators on real student-led projects.',
    skills: ['Flutter', 'UI/UX', 'Dart', 'Firebase', 'Prototyping'],
    learningSkills: [
      'Japanese',
      'Acoustic Guitar',
      'Startup Pitching',
      'Calisthenics',
    ],
    primaryCategory: TalentCategory.development,
    followersCount: 48,
    accentIndex: 0,
    isVerified: true,
    isCurrentUser: true,
  );

  static List<StudentProfile> get students => const [
    StudentProfile(
      id: 's1',
      name: 'Aarav Menon',
      headline: 'Product Designer & Motion Enthusiast',
      department: 'Visual Communication',
      year: 'Final Year',
      bio:
          'Turning messy campus problems into calm, accessible interfaces with Figma micro-interactions and bold editorial typography.',
      skills: ['Figma', 'Motion Design', 'Design Systems', 'User Research'],
      primaryCategory: TalentCategory.design,
      followersCount: 192,
      accentIndex: 3,
      isVerified: true,
    ),
    StudentProfile(
      id: 's2',
      name: 'Meera Nair',
      headline: 'Indie Vocalist & Lo-Fi Producer',
      department: 'Computer Science',
      year: '2nd Year',
      bio:
          'Blending Carnatic melodies with warm synth chords. Performing live at acoustic evenings and producing background scores for student short films.',
      skills: ['Songwriting', 'Ableton Live', 'Vocals', 'Acoustic Guitar'],
      primaryCategory: TalentCategory.music,
      followersCount: 318,
      accentIndex: 1,
      isVerified: true,
    ),
    StudentProfile(
      id: 's3',
      name: 'Karthik Rajan',
      headline: 'Robotics Lead & Embedded Developer',
      department: 'Electronics & Comm.',
      year: '3rd Year',
      bio:
          'Building autonomous rovers, line followers, and low-power sensor nodes with ESP32 and ROS. Always happy to mentor first-years.',
      skills: ['ROS', 'ESP32', 'C++', 'PCB Design', '3D Printing'],
      primaryCategory: TalentCategory.robotics,
      followersCount: 164,
      accentIndex: 4,
      isVerified: true,
    ),
    StudentProfile(
      id: 's4',
      name: 'Diya Subramanian',
      headline: 'Street Photographer & Visual Storyteller',
      department: 'Media Studies',
      year: '2nd Year',
      bio:
          'Chasing monsoon reflections, golden hour architecture, and candid campus moments on 35mm and digital mirrorless.',
      skills: ['Lightroom', 'Street Photo', 'Portraits', 'Color Grading'],
      primaryCategory: TalentCategory.photography,
      followersCount: 274,
      accentIndex: 2,
      isVerified: true,
    ),
    StudentProfile(
      id: 's5',
      name: 'Vikram Iyer',
      headline: 'Applied ML & Computer Vision Builder',
      department: 'Data Science',
      year: 'Final Year',
      bio:
          'Shipping lightweight edge AI models that help students with sign-language translation, study summarization, and campus accessibility.',
      skills: ['PyTorch', 'TensorFlow Lite', 'Python', 'FastAPI', 'OpenCV'],
      primaryCategory: TalentCategory.aiMl,
      followersCount: 229,
      accentIndex: 6,
      isVerified: true,
    ),
    StudentProfile(
      id: 's6',
      name: 'Nandini Rao',
      headline: 'Digital Illustrator & Mural Artist',
      department: 'Fine Arts',
      year: '3rd Year',
      bio:
          'Drawing expressive botanical worlds, zine covers, and vibrant campus murals inspired by South Indian folk motifs.',
      skills: ['Procreate', 'Acrylics', 'Character Art', 'Storyboarding'],
      primaryCategory: TalentCategory.art,
      followersCount: 205,
      accentIndex: 5,
    ),
    StudentProfile(
      id: 's7',
      name: 'Rohan Sharma',
      headline: 'Choreographer & Stage Director',
      department: 'Commerce',
      year: 'Final Year',
      bio:
          'Leading the campus contemporary dance crew and directing high-energy cultural fest finales across inter-college stages.',
      skills: ['Contemporary', 'Choreography', 'Lighting Cues', 'Acting'],
      primaryCategory: TalentCategory.performing,
      followersCount: 286,
      accentIndex: 7,
      isVerified: true,
    ),
    StudentProfile(
      id: 's8',
      name: 'Kavya Krishnan',
      headline: 'Polyglot Tutor & Public Speaker',
      department: 'English Literature',
      year: '3rd Year',
      bio:
          'Helping students build confidence in conversational Tamil, Japanese, French, and crisp presentation storytelling through weekly peer circles.',
      skills: ['Japanese', 'French', 'Public Speaking', 'Translation'],
      primaryCategory: TalentCategory.languages,
      followersCount: 184,
      accentIndex: 4,
      isVerified: true,
    ),
    StudentProfile(
      id: 's9',
      name: 'Arjun Verma',
      headline: 'Calisthenics Coach & Wellness Lead',
      department: 'Physical Education',
      year: 'Final Year',
      bio:
          'Hosting sunrise bodyweight mobility sessions, posture resets for hostel coders, and beginner-friendly 5K running plans.',
      skills: ['Calisthenics', 'Mobility', 'HIIT', 'Nutrition Basics'],
      primaryCategory: TalentCategory.fitness,
      followersCount: 241,
      accentIndex: 6,
      isVerified: true,
    ),
    StudentProfile(
      id: 's10',
      name: 'Shreya Patel',
      headline: 'Campus Founder & Pitch Strategist',
      department: 'Business Administration',
      year: '3rd Year',
      bio:
          'Advising student startups on lean validation, pricing models, sponsorship decks, and practical personal finance fundamentals.',
      skills: ['Pitch Decks', 'Marketing', 'Finance', 'Product Strategy'],
      primaryCategory: TalentCategory.business,
      followersCount: 215,
      accentIndex: 2,
      isVerified: true,
    ),
  ];

  static List<ShowcasePost> get posts {
    final now = DateTime.now();
    return [
      ShowcasePost(
        id: 'p1',
        authorId: 's1',
        title: 'CampusPulse Design System 2.0',
        description:
            'A complete Material 3 component library designed for student clubs. Includes accessible color tokens, event poster templates, schedule cards, and interactive prototypes built in Figma over six weekends.',
        category: TalentCategory.design,
        tags: ['Design System', 'Figma', 'Accessibility'],
        accentIndex: 3,
        createdAt: now.subtract(const Duration(hours: 3)),
        likesCount: 84,
        projectLink: 'figma.com/@aarav/campuspulse',
        isFeatured: true,
        rating: 4.9,
      ),
      ShowcasePost(
        id: 'p2',
        authorId: 's5',
        title: 'SignBridge: Offline Sign Language Tutor',
        description:
            'Lightweight on-device hand gesture recognizer trained on 14,000 curated frames to help beginners practice everyday sign language phrases right from their phone with zero cloud latency.',
        category: TalentCategory.aiMl,
        tags: ['Edge AI', 'Computer Vision', 'Accessibility'],
        accentIndex: 6,
        createdAt: now.subtract(const Duration(hours: 9)),
        likesCount: 126,
        projectLink: 'github.com/vikram-ml/signbridge',
        isFeatured: true,
        rating: 4.9,
      ),
      ShowcasePost(
        id: 'p3',
        authorId: 's2',
        title: 'Midnight Courtyard — Acoustic EP',
        description:
            'Three original tracks recorded live inside the open-air quadrangle after rain. Featuring layered acoustic guitar, soft percussive loops, and bilingual lyrics about final-year friendships.',
        category: TalentCategory.music,
        tags: ['Original EP', 'Acoustic', 'Live Session'],
        accentIndex: 1,
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
        likesCount: 142,
        projectLink: 'soundcloud.com/meera-nair/midnight-courtyard',
        isFeatured: true,
        rating: 4.8,
      ),
      ShowcasePost(
        id: 'p4',
        authorId: 'me',
        title: 'StudySprint Focus Companion',
        description:
            'A clean Flutter Pomodoro and exam revision planner built for classmates preparing for semester finals. Features offline session streaks, calm themes, and distraction-free timers.',
        category: TalentCategory.development,
        tags: ['Flutter', 'Material 3', 'Offline-First'],
        accentIndex: 0,
        createdAt: now.subtract(const Duration(days: 2)),
        likesCount: 61,
        projectLink: 'github.com/dharani26bscit/studysprint',
        rating: 4.7,
      ),
      ShowcasePost(
        id: 'p5',
        authorId: 's3',
        title: 'AgriBot Mini: Autonomous Soil Rover',
        description:
            'A compact solar-assisted rover engineered by our robotics squad to map moisture levels across raised garden beds and stream readings over Bluetooth to a mobile dashboard.',
        category: TalentCategory.robotics,
        tags: ['ESP32', 'Autonomous', 'Green Tech'],
        accentIndex: 4,
        createdAt: now.subtract(const Duration(days: 3)),
        likesCount: 98,
        projectLink: 'github.com/karthik-bot/agribot-mini',
        rating: 4.8,
      ),
      ShowcasePost(
        id: 'p6',
        authorId: 's4',
        title: 'Monsoon Silhouettes Photo Essay',
        description:
            'Twelve high-contrast frames documenting the first heavy July showers around the library steps, bus bays, and lantern-lit tea stalls just outside the south gate.',
        category: TalentCategory.photography,
        tags: ['Photo Essay', 'Monsoon', 'Street'],
        accentIndex: 2,
        createdAt: now.subtract(const Duration(days: 4)),
        likesCount: 113,
        rating: 4.9,
      ),
      ShowcasePost(
        id: 'p7',
        authorId: 's6',
        title: 'Botanical Folk Zine — Issue 04',
        description:
            'A 24-page illustrated zine pairing campus flora sketches with short student poems. Printed on recycled paper for the annual Art Guild charity bazaar.',
        category: TalentCategory.art,
        tags: ['Illustration', 'Zine', 'Folk Art'],
        accentIndex: 5,
        createdAt: now.subtract(const Duration(days: 6)),
        likesCount: 77,
        rating: 4.7,
      ),
      ShowcasePost(
        id: 'p8',
        authorId: 's7',
        title: 'Echoes of Rhythm — Stage Finale',
        description:
            'Choreography blueprint, synchronized lighting cues, and behind-the-scenes rehearsal breakdown from our first-place contemporary ensemble performance at Spectra Fest.',
        category: TalentCategory.performing,
        tags: ['Dance', 'Stage Production', 'Inter-College'],
        accentIndex: 7,
        createdAt: now.subtract(const Duration(days: 8)),
        likesCount: 95,
        rating: 4.8,
      ),
      ShowcasePost(
        id: 'p9',
        authorId: 's3',
        title: 'Cloud & Edge Tech Starter Kit',
        description:
            'A hands-on cheat sheet and weekend lab covering REST APIs, container basics, MQTT sensors, and deploying student side-projects smoothly.',
        category: TalentCategory.technology,
        tags: ['Technology', 'Cloud', 'APIs'],
        accentIndex: 0,
        createdAt: now.subtract(const Duration(hours: 14)),
        likesCount: 109,
        projectLink: 'github.com/karthik-bot/campus-tech-kit',
        isFeatured: true,
        rating: 5.0,
      ),
      ShowcasePost(
        id: 'p10',
        authorId: 's8',
        title: '30-Day Conversational Japanese Club',
        description:
            'Bite-sized hiragana flashcards, anime listening clubs, and 15-minute speaking pairs designed for complete beginners balancing semester classes.',
        category: TalentCategory.languages,
        tags: ['Japanese', 'Speaking', 'Languages'],
        accentIndex: 4,
        createdAt: now.subtract(const Duration(days: 1, hours: 12)),
        likesCount: 88,
        rating: 4.8,
      ),
      ShowcasePost(
        id: 'p11',
        authorId: 's9',
        title: '15-Minute Desk Mobility & Core Reset',
        description:
            'Zero-equipment routine crafted for students spending long hours coding or studying. Relieves shoulder tightness and boosts afternoon energy.',
        category: TalentCategory.fitness,
        tags: ['Fitness', 'Mobility', 'Wellness'],
        accentIndex: 6,
        createdAt: now.subtract(const Duration(days: 2, hours: 6)),
        likesCount: 131,
        rating: 4.9,
      ),
      ShowcasePost(
        id: 'p12',
        authorId: 's10',
        title: 'Zero-to-One Student Pitch Playbook',
        description:
            'Reusable 10-slide pitch deck template, market sizing framework, and sponsor outreach scripts refined across four inter-college startup finals.',
        category: TalentCategory.business,
        tags: ['Business', 'Startups', 'Pitching'],
        accentIndex: 2,
        createdAt: now.subtract(const Duration(days: 3, hours: 5)),
        likesCount: 104,
        rating: 4.7,
      ),
    ];
  }

  static List<ShowcaseComment> get comments {
    final now = DateTime.now();
    return [
      ShowcaseComment(
        id: 'c1',
        postId: 'p1',
        authorName: 'Meera Nair',
        authorInitials: 'MN',
        body:
            'The event poster templates saved our music club hours last week. Clean spacing!',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      ShowcaseComment(
        id: 'c2',
        postId: 'p1',
        authorName: 'Vikram Iyer',
        authorInitials: 'VI',
        body: 'Love the dark mode contrast tokens — definitely borrowing ideas.',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      ShowcaseComment(
        id: 'c3',
        postId: 'p2',
        authorName: 'Aarav Menon',
        authorInitials: 'AM',
        body:
            'Running this fully offline is huge. Would love to help polish the practice UI!',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      ShowcaseComment(
        id: 'c4',
        postId: 'p3',
        authorName: 'Diya Subramanian',
        authorInitials: 'DS',
        body: 'Track 2 hits so differently during evening walks. Keep going!',
        createdAt: now.subtract(const Duration(hours: 18)),
      ),
      ShowcaseComment(
        id: 'c5',
        postId: 'p4',
        authorName: 'Karthik Rajan',
        authorInitials: 'KR',
        body: 'Used this while debugging my microcontroller lab — super smooth.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<TalentEvent> get events {
    final now = DateTime.now();
    return [
      TalentEvent(
        id: 'e1',
        title: 'Talenta Buildathon 2027',
        organizer: 'Developer Student Club',
        category: TalentCategory.development,
        venue: 'Innovation Hub · Hall B',
        dateTime: now.add(const Duration(days: 4, hours: 10)),
        summary:
            'A 24-hour sprint to prototype mobile or web tools that improve campus life. Teams of up to 4 builders with mentor checkpoints, midnight snacks, and live demo pitches.',
        prize: '₹40,000 + Cloud Credits',
        capacity: 120,
        registeredCount: 94,
        accentIndex: 0,
      ),
      TalentEvent(
        id: 'e2',
        title: 'Twilight Acoustic Unplugged',
        organizer: 'Cadence Music Society',
        category: TalentCategory.music,
        venue: 'Open-Air Quadrangle',
        dateTime: now.add(const Duration(days: 7, hours: 17)),
        summary:
            'Bring your guitar, keys, flute, or voice for an intimate sunset showcase. Original compositions and acoustic covers welcome — soundcheck opens an hour prior.',
        prize: 'Studio Recording Session',
        capacity: 80,
        registeredCount: 58,
        accentIndex: 1,
      ),
      TalentEvent(
        id: 'e3',
        title: 'FrameShift: 48h Photo Walk',
        organizer: 'Shutterbugs Collective',
        category: TalentCategory.photography,
        venue: 'South Gate Plaza',
        dateTime: now.add(const Duration(days: 10, hours: 6)),
        summary:
            'Capture three themed street stories across the neighborhood within 48 hours. Finalists are printed and exhibited along the main library corridor.',
        prize: 'Exhibition Feature + Gear Voucher',
        capacity: 60,
        registeredCount: 41,
        accentIndex: 2,
      ),
      TalentEvent(
        id: 'e4',
        title: 'PixelCraft UI/UX Jam',
        organizer: 'Design Guild',
        category: TalentCategory.design,
        venue: 'Design Studio 302',
        dateTime: now.add(const Duration(days: 13, hours: 9)),
        summary:
            'Redesign a real-world civic service flow in 6 hours. Critiqued by alumni product designers focusing on clarity, accessibility, and motion storytelling.',
        prize: '₹15,000 + Portfolio Review',
        capacity: 50,
        registeredCount: 36,
        accentIndex: 3,
      ),
      TalentEvent(
        id: 'e5',
        title: 'RoboArena Line & Maze Challenge',
        organizer: 'Mechatronics Lab',
        category: TalentCategory.robotics,
        venue: 'Engineering Atrium',
        dateTime: now.add(const Duration(days: 18, hours: 11)),
        summary:
            'Pit your custom autonomous bots against high-speed curves and adaptive maze obstacles. Open hardware specs and beginner starter kits available.',
        prize: '₹25,000 + Lab Grant',
        capacity: 40,
        registeredCount: 29,
        accentIndex: 4,
      ),
      TalentEvent(
        id: 'e6',
        title: 'AI for Good Pitch Day',
        organizer: 'Data Science Forum',
        category: TalentCategory.aiMl,
        venue: 'Seminar Auditorium',
        dateTime: now.add(const Duration(days: 22, hours: 14)),
        summary:
            'Present responsible, lightweight machine learning ideas tackling education, climate, or local accessibility challenges in a crisp 5-minute demo.',
        prize: 'Research Grant + Mentorship',
        capacity: 100,
        registeredCount: 63,
        accentIndex: 6,
      ),
    ];
  }

  static List<SkillRequest> get requests {
    final now = DateTime.now();
    return [
      SkillRequest(
        id: 'r1',
        studentId: 's1',
        skillTopic: 'Flutter UI Animations',
        message:
            'Hey! Loved your StudySprint app. Could we do a quick 30-min swap? I can review your Figma flows in return.',
        category: TalentCategory.design,
        direction: RequestDirection.incoming,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      SkillRequest(
        id: 'r2',
        studentId: 's5',
        skillTopic: 'On-Device AI Integration',
        message:
            'Want to pair up for Talenta Buildathon and connect SignBridge TFLite models to a Flutter frontend?',
        category: TalentCategory.technology,
        direction: RequestDirection.incoming,
        createdAt: now.subtract(const Duration(hours: 8)),
      ),
      SkillRequest(
        id: 'r3',
        studentId: 's2',
        skillTopic: 'Acoustic Production Basics',
        message:
            'Would love to learn how you record clean outdoor guitar audio for reels and short demos.',
        category: TalentCategory.music,
        direction: RequestDirection.sent,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      SkillRequest(
        id: 'r4',
        studentId: 's3',
        skillTopic: 'ESP32 Bluetooth Telemetry',
        message:
            'Happy to collaborate on the mobile dashboard for AgriBot Mini this semester!',
        category: TalentCategory.technology,
        direction: RequestDirection.incoming,
        createdAt: now.subtract(const Duration(days: 2)),
        status: RequestStatus.accepted,
      ),
      SkillRequest(
        id: 'r5',
        studentId: 's8',
        skillTopic: 'Japanese Speaking Practice',
        message:
            'Looking for a 20-minute conversational intro session before the language club meetup.',
        category: TalentCategory.languages,
        direction: RequestDirection.sent,
        createdAt: now.subtract(const Duration(days: 3)),
        status: RequestStatus.accepted,
      ),
      SkillRequest(
        id: 'r6',
        studentId: 's9',
        skillTopic: 'Posture & Mobility Reset',
        message:
            'Could we swap a Flutter starter walkthrough for your 15-minute desk stretch routine?',
        category: TalentCategory.fitness,
        direction: RequestDirection.incoming,
        createdAt: now.subtract(const Duration(days: 4)),
        status: RequestStatus.rejected,
      ),
      SkillRequest(
        id: 'r7',
        studentId: 's10',
        skillTopic: 'Startup Pitch Deck Review',
        message:
            'Thanks for sharing the 10-slide framework — really helped tighten our Buildathon pitch!',
        category: TalentCategory.business,
        direction: RequestDirection.sent,
        createdAt: now.subtract(const Duration(days: 6)),
        status: RequestStatus.completed,
      ),
      SkillRequest(
        id: 'r8',
        studentId: 's6',
        skillTopic: 'Botanical Sketching Basics',
        message:
            'Completed our weekend art jam session! Loved learning shading tips for zine covers.',
        category: TalentCategory.art,
        direction: RequestDirection.incoming,
        createdAt: now.subtract(const Duration(days: 7)),
        status: RequestStatus.completed,
      ),
    ];
  }

  static List<ChatMessage> get chatMessages {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: 'm1',
        peerId: 's3',
        text: 'Hey! Excited to build the AgriBot Bluetooth dashboard together.',
        isFromMe: false,
        sentAt: now.subtract(const Duration(hours: 3, minutes: 20)),
      ),
      ChatMessage(
        id: 'm2',
        peerId: 's3',
        text: 'Same here! I sketched the Flutter live telemetry screen already.',
        isFromMe: true,
        sentAt: now.subtract(const Duration(hours: 3, minutes: 10)),
      ),
      ChatMessage(
        id: 'm3',
        peerId: 's3',
        text: 'Awesome — want to test with the ESP32 node tomorrow at 4 PM?',
        isFromMe: false,
        sentAt: now.subtract(const Duration(hours: 2, minutes: 45)),
      ),
      ChatMessage(
        id: 'm4',
        peerId: 's8',
        text: 'Konnichiwa! Ready for our 20-minute Japanese speaking swap?',
        isFromMe: false,
        sentAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      ChatMessage(
        id: 'm5',
        peerId: 's8',
        text: 'Yes! I practiced greetings and self-intro phrases all week.',
        isFromMe: true,
        sentAt: now.subtract(const Duration(days: 1, hours: 1)),
      ),
      ChatMessage(
        id: 'm6',
        peerId: 's10',
        text: 'Great pitch run! Let me know if you want another slide review.',
        isFromMe: false,
        sentAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  static List<AppNotification> get notifications {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        type: NotificationType.request,
        title: 'New skill swap request',
        body: 'Aarav Menon wants to swap Figma reviews for Flutter UI Animations.',
        studentId: 's1',
        relatedTopic: 'Flutter UI Animations',
        createdAt: now.subtract(const Duration(minutes: 42)),
      ),
      AppNotification(
        id: 'n2',
        type: NotificationType.accepted,
        title: 'Request accepted!',
        body: 'Kavya Krishnan accepted your Japanese Speaking Practice request.',
        studentId: 's8',
        relatedTopic: 'Japanese Speaking Practice',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'n3',
        type: NotificationType.request,
        title: 'Buildathon collab invite',
        body: 'Vikram Iyer invited you to pair up on On-Device AI Integration.',
        studentId: 's5',
        relatedTopic: 'On-Device AI Integration',
        createdAt: now.subtract(const Duration(hours: 7)),
      ),
      AppNotification(
        id: 'n4',
        type: NotificationType.accepted,
        title: 'Skill collaboration started',
        body: 'Karthik Rajan is ready to work on ESP32 Bluetooth Telemetry.',
        studentId: 's3',
        relatedTopic: 'ESP32 Bluetooth Telemetry',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'n5',
        type: NotificationType.completed,
        title: 'Exchange completed',
        body: 'Your Startup Pitch Deck Review exchange with Shreya Patel is complete!',
        studentId: 's10',
        relatedTopic: 'Startup Pitch Deck Review',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'n6',
        type: NotificationType.completed,
        title: 'Exchange completed',
        body: 'Botanical Sketching Basics with Nandini Rao has been marked completed.',
        studentId: 's6',
        relatedTopic: 'Botanical Sketching Basics',
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
      ),
    ];
  }
}
