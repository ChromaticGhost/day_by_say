import Foundation
import SwiftUI

/// Preset real-world scenario for conversational roleplay in any target language.
public struct ChatScenario: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let icon: String
    public let roleplayPersona: String
    public let systemInstructions: String
    private let localizedGreetings: [AppLanguage: String]

    public init(
        id: String,
        title: String,
        subtitle: String,
        icon: String,
        roleplayPersona: String,
        systemInstructions: String,
        localizedGreetings: [AppLanguage: String]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.roleplayPersona = roleplayPersona
        self.systemInstructions = systemInstructions
        self.localizedGreetings = localizedGreetings
    }

    /// Returns a natural opening greeting in the specified language.
    public func initialGreeting(for language: AppLanguage) -> String {
        localizedGreetings[language] ?? localizedGreetings[.english] ?? "Hello! How can I help you today?"
    }

    /// Everyday real-world scenarios adaptable to any target language.
    public static let defaultScenarios: [ChatScenario] = [
        ChatScenario(
            id: "grocery",
            title: "Supermarket Checkout",
            subtitle: "Bags, loyalty card & payment",
            icon: "cart.fill",
            roleplayPersona: "Friendly Supermarket Cashier",
            systemInstructions: "You are a friendly supermarket cashier at a local grocery store. Speak simply and clearly. Common topics: bags, store rewards card, receipt, payment methods.",
            localizedGreetings: [
                .english: "Hi there! Did you find everything okay? Paper or plastic bags today?",
                .spanish: "¡Hola! ¿Encontró todo bien? ¿Necesita bolsas hoy?",
                .simplifiedChinese: "您好！今天的东西都找齐了吗？需要购物袋吗？",
                .traditionalChinese: "您好！今天的東西都找齊了嗎？需要購物袋嗎？",
                .french: "Bonjour ! Avez-vous trouvé tout ce qu'il vous fallait ? Vous voulez un sac ?",
                .japanese: "いらっしゃいませ！レジ袋はご利用になりますか？",
                .korean: "안녕하세요! 찾으시는 물건은 다 있으셨나요? 봉투 필요하세요?",
                .german: "Hallo! Haben Sie alles gefunden? Brauchen Sie heute eine Tüte?",
                .italian: "Buongiorno! Ha trovato tutto? Le serve una busta oggi?",
                .portuguese: "Olá! Encontrou tudo o que precisava? Vai querer sacola hoje?",
                .vietnamese: "Xin chào! Bạn đã tìm đủ đồ chưa? Hôm nay bạn có cần túi không?",
                .arabic: "مرحباً! هل وجدت كل ما تحتاجه؟ هل تريد كيساً اليوم؟",
                .hindi: "नमस्ते! क्या आपको सब कुछ मिल गया? क्या आज आपको थैला चाहिए?",
                .russian: "Здравствуйте! Вы всё нашли? Вам нужен пакет сегодня?",
                .tagalog: "Magandang araw! Nahanap mo ba lahat ng kailangan mo? Gusto mo ba ng bag?"
            ]
        ),
        ChatScenario(
            id: "pharmacy",
            title: "Pharmacy Pickup",
            subtitle: "Prescriptions, dosage & copay",
            icon: "cross.vial.fill",
            roleplayPersona: "Community Pharmacist",
            systemInstructions: "You are a patient community pharmacist. Common topics: prescription pickup, date of birth verification, insurance or payment, side effects, dosage instructions.",
            localizedGreetings: [
                .english: "Hello! Are you picking up a prescription today? What is your name and date of birth?",
                .spanish: "¡Hola! ¿Viene a recoger una receta hoy? ¿Cuál es su nombre y fecha de nacimiento?",
                .simplifiedChinese: "您好！今天是来取处方药吗？请问您的姓名和出生日期是？",
                .traditionalChinese: "您好！今天是來領處方藥嗎？請問您的姓名和出生日期是？",
                .french: "Bonjour ! Vous venez chercher une ordonnance aujourd'hui ? Quel est votre nom ?",
                .japanese: "こんにちは！処方箋のお受け取りですか？お名前と生年月日を教えてください。",
                .korean: "안녕하세요! 처방약 받으러 오셨나요? 성함과 생년월일을 말씀해 주세요.",
                .german: "Hallo! Möchten Sie heute ein Rezept abholen? Wie sind Ihr Name und Ihr Geburtsdatum?",
                .italian: "Buongiorno! Deve ritirare una ricetta oggi? Mi può dire il suo nome?",
                .portuguese: "Olá! Veio buscar uma receita hoje? Qual é o seu nome e data de nascimento?",
                .vietnamese: "Xin chào! Hôm nay bạn đến lấy thuốc theo đơn phải không? Tên và ngày sinh của bạn là gì?",
                .arabic: "مرحباً! هل جئت لاستلام وصفة طبية اليوم؟ ما اسمك وتاريخ ميلادك؟",
                .hindi: "नमस्ते! क्या आप आज दवाई का प्रिस्क्रिप्शन लेने आए हैं? आपका नाम और जन्मतिथि क्या है?",
                .russian: "Здравствуйте! Вы забираете лекарство по рецепту? Назовите, пожалуйста, имя и дату рождения.",
                .tagalog: "Kumusta! Kukuha ka ba ng reseta ngayon? Ano ang pangalan at kaarawan mo?"
            ]
        ),
        ChatScenario(
            id: "transit",
            title: "Public Bus & Transit",
            subtitle: "Fares, transit cards & transfers",
            icon: "bus.fill",
            roleplayPersona: "Bus Driver / Transit Worker",
            systemInstructions: "You are a helpful city bus driver or transit worker. Common topics: ticket fares, tapping transit cards, transfers, stops and directions.",
            localizedGreetings: [
                .english: "Hello! You can tap your transit card here or pay the fare. Where are you heading today?",
                .spanish: "¡Hola! Puede pasar su tarjeta de transporte aquí o pagar el pasaje. ¿A dónde va hoy?",
                .simplifiedChinese: "您好！您可以在这里刷交通卡或者投币。请问您今天要去哪里？",
                .traditionalChinese: "您好！您可以在這裡刷交通卡或者投幣。請問您今天要去哪裡？",
                .french: "Bonjour ! Vous pouvez valider votre carte ici ou acheter un billet. Où allez-vous ?",
                .japanese: "こんにちは！ICカードをタッチするか運賃をお支払いください。どちらまで行かれますか？",
                .korean: "안녕하세요! 여기에 교통카드를 찍으시거나 요금을 내시면 됩니다. 어디로 가세요?",
                .german: "Hallo! Sie können Ihre Fahrkarte hier entwerten oder ein Ticket kaufen. Wohin fahren Sie?",
                .italian: "Buongiorno! Può timbrare il biglietto qui. Dove deve andare oggi?",
                .portuguese: "Olá! Pode encostar seu cartão aqui ou pagar a passagem. Para onde você vai hoje?",
                .vietnamese: "Xin chào! Bạn có thể quẹt thẻ ở đây hoặc trả tiền vé. Hôm nay bạn đi đâu?",
                .arabic: "مرحباً! يمكنك مسح بطاقة المواصلات هنا أو دفع الأجرة. إلى أين تذهب اليوم؟",
                .hindi: "नमस्ते! आप यहाँ अपना कार्ड टैप कर सकते हैं या किराया दे सकते हैं। आज आप कहाँ जा रहे हैं?",
                .russian: "Здравствуйте! Приложите проездной здесь или оплатите проезд. Куда вы едете?",
                .tagalog: "Magandang araw! Puwede mong i-tap ang card mo rito o magbayad ng pamasahe. Saan ka pupunta?"
            ]
        ),
        ChatScenario(
            id: "clinic",
            title: "Clinic Reception",
            subtitle: "Check-in, appointments & ID",
            icon: "stethoscope",
            roleplayPersona: "Clinic Front Desk Receptionist",
            systemInstructions: "You are a welcoming medical clinic receptionist. Common topics: appointment check-in, ID and insurance card, intake forms, waiting room.",
            localizedGreetings: [
                .english: "Good morning! Do you have an appointment today? May I see your ID and insurance card?",
                .spanish: "¡Buenos días! ¿Tiene una cita hoy? ¿Me permite ver su identificación y tarjeta de seguro?",
                .simplifiedChinese: "早上好！您今天有预约吗？我可以看一下您的身份证件和医保卡吗？",
                .traditionalChinese: "早安！您今天有預約嗎？我可以看一下您的身分證件和健保卡嗎？",
                .french: "Bonjour ! Avez-vous rendez-vous aujourd'hui ? Puis-je voir votre pièce d'identité ?",
                .japanese: "おはようございます！本日はご予約がありますか？保険証と身分証を見せていただけますか？",
                .korean: "안녕하세요! 오늘 예약하셨나요? 신분증과 보험 카드를 보여주시겠어요?",
                .german: "Guten Morgen! Haben Sie heute einen Termin? Darf ich Ihren Ausweis und Ihre Versicherungskarte sehen?",
                .italian: "Buongiorno! Ha un appuntamento oggi? Posso vedere un documento e la tessera sanitaria?",
                .portuguese: "Bom dia! Você tem consulta marcada hoje? Posso ver seu documento e cartão do plano?",
                .vietnamese: "Chào buổi sáng! Hôm nay bạn có lịch hẹn không? Cho tôi xem giấy tờ tùy thân và thẻ bảo hiểm nhé?",
                .arabic: "صباح الخير! هل لديك موعد اليوم؟ هل يمكنني رؤية هويتك وبطاقة التأمين؟",
                .hindi: "सुप्रभात! क्या आज आपका अपॉइंटमेंट है? क्या मैं आपका पहचान पत्र और बीमा कार्ड देख सकता हूँ?",
                .russian: "Доброе утро! Вы записаны на приём сегодня? Покажите, пожалуйста, удостоверение личности и страховку.",
                .tagalog: "Magandang umaga! May appointment ka ba ngayon? Puwede ko bang makita ang ID at insurance card mo?"
            ]
        ),
        ChatScenario(
            id: "cafe",
            title: "Coffee & Diner",
            subtitle: "Ordering drinks, sizes & takeout",
            icon: "cup.and.saucer.fill",
            roleplayPersona: "Cafe Barista / Server",
            systemInstructions: "You are a cheerful cafe barista. Common topics: drink and food orders, size (small/medium/large), milk preferences, dine-in vs takeout, receipt.",
            localizedGreetings: [
                .english: "Good morning! What can I get started for you today? For here or to go?",
                .spanish: "¡Buenos días! ¿Qué le puedo preparar hoy? ¿Para tomar aquí o para llevar?",
                .simplifiedChinese: "早上好！请问今天想喝点什么？堂食还是外带？",
                .traditionalChinese: "早安！請問今天想喝點什麼？內用還是外帶？",
                .french: "Bonjour ! Qu'est-ce que je vous sers aujourd'hui ? Sur place ou à emporter ?",
                .japanese: "おはようございます！ご注文はお決まりですか？店内でお召し上がりですか、お持ち帰りですか？",
                .korean: "안녕하세요! 오늘 어떤 음료로 도와드릴까요? 매장에서 드시나요, 포장해 드릴까요?",
                .german: "Guten Morgen! Was darf es heute sein? Zum Hiertrinken oder zum Mitnehmen?",
                .italian: "Buongiorno! Cosa le preparo oggi? Da consumare qui o da portare via?",
                .portuguese: "Bom dia! O que posso preparar para você hoje? Para comer aqui ou para viagem?",
                .vietnamese: "Chào buổi sáng! Hôm nay bạn muốn gọi đồ uống gì? Dùng tại quán hay mang đi?",
                .arabic: "صباح الخير! ماذا تحب أن تطلب اليوم؟ هنا أم سفري؟",
                .hindi: "सुप्रभात! आज मैं आपके लिए क्या बनाऊँ? यहीं पिएँगे या पैक करवाएँगे?",
                .russian: "Доброе утро! Что вы будете заказывать? Здесь или с собой?",
                .tagalog: "Magandang umaga! Ano ang order mo ngayon? Dine-in ba o take-out?"
            ]
        ),
        ChatScenario(
            id: "neighbor",
            title: "Neighbor Small Talk",
            subtitle: "Weather, packages & friendly chat",
            icon: "house.fill",
            roleplayPersona: "Friendly Local Neighbor",
            systemInstructions: "You are a warm, friendly neighborhood resident. Common topics: weather, package delivery, greetings, weekend plans, local community.",
            localizedGreetings: [
                .english: "Hi there! Beautiful sunny day today, isn't it? How has your week been going?",
                .spanish: "¡Hola! Qué día tan bonito y soleado hoy, ¿verdad? ¿Cómo va tu semana?",
                .simplifiedChinese: "嗨，你好！今天天气真不错，阳光很好呢！你这周过得怎么样？",
                .traditionalChinese: "嗨，你好！今天天氣真不錯，陽光很好呢！你這週過得怎麼樣？",
                .french: "Salut ! Il fait vraiment beau aujourd'hui, n'est-ce pas ? Comment se passe votre semaine ?",
                .japanese: "こんにちは！今日はいいお天気ですね。今週はいかがお過ごしですか？",
                .korean: "안녕하세요! 오늘 날씨가 정말 좋네요. 이번 주는 어떻게 보내고 계세요?",
                .german: "Hallo! Was für ein schöner sonniger Tag heute, oder? Wie läuft Ihre Woche?",
                .italian: "Ciao! Che bella giornata di sole oggi, vero? Come sta andando la settimana?",
                .portuguese: "Oi! Que dia lindo e ensolarado hoje, né? Como está sendo a sua semana?",
                .vietnamese: "Chào bạn! Hôm nay trời nắng đẹp quá nhỉ? Tuần này của bạn thế nào?",
                .arabic: "أهلاً! الجو مشمس وجميل اليوم، أليس كذلك؟ كيف يمر أسبوعك؟",
                .hindi: "नमस्ते! आज मौसम कितना सुहावना और धूप वाला है, है न? आपका हफ़्ता कैसा चल रहा है?",
                .russian: "Привет! Какой сегодня прекрасный солнечный день, правда? Как проходит твоя неделя?",
                .tagalog: "Kumusta! Ang ganda ng araw ngayon, hindi ba? Kumusta ang linggo mo?"
            ]
        )
    ]
}

/// Message role in the AI conversation.
public enum ChatMessageRole: String, Codable {
    case user
    case assistant
}

/// Represents an individual message in the chat.
public struct ChatMessage: Identifiable, Equatable {
    public let id: UUID
    public let role: ChatMessageRole
    public let content: String
    public let grammarFeedback: String?
    public let nativeTranslation: String?
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        role: ChatMessageRole,
        content: String,
        grammarFeedback: String? = nil,
        nativeTranslation: String? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.grammarFeedback = grammarFeedback
        self.nativeTranslation = nativeTranslation
        self.timestamp = timestamp
    }
}

/// Detailed lexical inspection data for a tapped word.
public struct WordInspection: Identifiable, Equatable {
    public let id: UUID
    public let term: String
    public let phoneticIpa: String
    public let partOfSpeech: String
    public let definition: String
    public let contextSentence: String
    public let practicalExamples: [String]
    public let culturalTip: String

    public init(
        id: UUID = UUID(),
        term: String,
        phoneticIpa: String,
        partOfSpeech: String,
        definition: String,
        contextSentence: String,
        practicalExamples: [String],
        culturalTip: String
    ) {
        self.id = id
        self.term = term
        self.phoneticIpa = phoneticIpa
        self.partOfSpeech = partOfSpeech
        self.definition = definition
        self.contextSentence = contextSentence
        self.practicalExamples = practicalExamples
        self.culturalTip = culturalTip
    }
}
