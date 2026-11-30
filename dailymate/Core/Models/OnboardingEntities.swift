//
//  AllergyItem.swift
//  dailymate
//
//  Created by ManhLe on 11/19/26.
//


import Foundation

public struct AllergyItem: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let name: String
    public let group: AllergyGroup?

    public var imageUrl : URL? {
        return URL(string: "https://raw.githubusercontent.com/concop19/daily-mate-assets/main/ingredients/icon/ingredient_\(id).webp")
    }
}

public struct BodyMetrics: Codable, Equatable, Sendable {
    public let heightCm: Double
    public let weightKg: Double
    public let measuredAt: Date
    public let note: String?
}

public struct Flashcard: Codable, Equatable, Identifiable, Sendable {
    public var id: String { dishId }
    public let dishId: String
    public let title: String
    public let imageURL: URL?
    public let label: String?
    public let tasteProfile: TasteVector
}

public struct TasteResult: Codable, Equatable, Sendable {
    public let tasteWeight: TasteVector
    public let source: TasteSource
    public let likedDishIds: [String]
    public let dislikedDishIds: [String]
}

public struct UserProfile: Codable, Equatable, Identifiable, Sendable {
    public var id: String { profileId }
    /// UUID (chuỗi thường) của dòng `user_profiles`, hoặc `OnboardingMapper.defaultProfileId`
    /// khi hồ sơ chưa tồn tại trên server.
    public var profileId: String
    public var displayName: String
    public var gender: Gender?
    public var birthYear: Int?
    public var age: Int?
    public var nation: Nation
    public var homeRegion: HomeRegion?
    public var dietType: DietType
    public var tasteWeight: TasteVector?
    public var likedDishIds: [String]
    public var dislikedDishIds: [String]
    /// Khoá dị ứng (`allergy_key`: nhóm như `"seafood"` hoặc id nguyên liệu như `"7"`),
    /// cùng định dạng với `personal.allergies` của API tìm món.
    public var allergies: [String] = []
    public var onboardingVersion: Int?
    public var onboardingCompletedAt: Date?
    /// `true` khi hồ sơ đã có dòng trong `user_profiles`.
    public var isPersisted: Bool = true

    public var needsOnboarding: Bool { onboardingCompletedAt == nil }

    enum CodingKeys: String, CodingKey {
        case profileId, displayName, gender, birthYear, age, nation, homeRegion, dietType
        case tasteWeight, likedDishIds, dislikedDishIds, allergies
        case onboardingVersion, onboardingCompletedAt, isPersisted
    }
}

extension UserProfile {
    /// Decode thủ công để cache cũ (chưa có `allergies`/`isPersisted`) vẫn đọc được.
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        profileId = try c.decode(String.self, forKey: .profileId)
        displayName = try c.decode(String.self, forKey: .displayName)
        gender = try c.decodeIfPresent(Gender.self, forKey: .gender)
        birthYear = try c.decodeIfPresent(Int.self, forKey: .birthYear)
        age = try c.decodeIfPresent(Int.self, forKey: .age)
        nation = try c.decode(Nation.self, forKey: .nation)
        homeRegion = try c.decodeIfPresent(HomeRegion.self, forKey: .homeRegion)
        dietType = try c.decode(DietType.self, forKey: .dietType)
        tasteWeight = try c.decodeIfPresent(TasteVector.self, forKey: .tasteWeight)
        likedDishIds = try c.decodeIfPresent([String].self, forKey: .likedDishIds) ?? []
        dislikedDishIds = try c.decodeIfPresent([String].self, forKey: .dislikedDishIds) ?? []
        allergies = try c.decodeIfPresent([String].self, forKey: .allergies) ?? []
        onboardingVersion = try c.decodeIfPresent(Int.self, forKey: .onboardingVersion)
        onboardingCompletedAt = try c.decodeIfPresent(Date.self, forKey: .onboardingCompletedAt)
        isPersisted = try c.decodeIfPresent(Bool.self, forKey: .isPersisted) ?? true
    }
}
