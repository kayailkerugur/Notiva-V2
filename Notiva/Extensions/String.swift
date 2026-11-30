//
//  String.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 28.04.2026.
//

import Foundation
import CryptoKit
import UIKit

extension String {
    var htmlToAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return nil }
        do {
            return try NSAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
            )
        } catch {
            return nil
        }
    }

    var htmlToString: String {
        htmlToAttributedString?.string ?? ""
    }
    
    var MD5: String {
        let computed = Insecure.MD5.hash(data: self.data(using: .utf8)!)
        return computed.map { String(format: "%02hhx", $0) }.joined()
    }
    
    func isValidPassword() -> Bool {
        let pattern = #"^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#\$%^&+=])(?=\S+$).{8,}$"#
        let regex = try? NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(location: 0, length: self.utf16.count)
        return regex?.firstMatch(in: self, options: [], range: range) != nil
    }
    
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    func validatePassword() -> String {
        let lengthRule = #".{8,}"#
        let specialCharacterRule = #"(?=.*[@#\$%^&+=])"#
        let lowercaseRule = #"(?=.*[a-z])"#
        let uppercaseRule = #"(?=.*[A-Z])"#
        
        let rules = [
            lengthRule: String(localized: "password.validation.minLength"),
            specialCharacterRule: String(localized: "password.validation.specialCharacter"),
            lowercaseRule: String(localized: "password.validation.lowercase"),
            uppercaseRule: String(localized: "password.validation.uppercase")
        ]
        
        for (rule, errorMessage) in rules {
            let regex = try! NSRegularExpression(pattern: rule, options: [])
            let range = NSRange(location: 0, length: self.utf16.count)
            
            guard regex.firstMatch(in: self, options: [], range: range) != nil else {
                return errorMessage
            }
        }
        
        return ""
    }
}

extension String {
    var isBlank: Bool {
        return self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var isPasswordValid: Bool {
        self.count >= 8 &&
        self.range(of: "[A-Z]", options: .regularExpression) != nil &&
        self.range(of: "[a-z]", options: .regularExpression) != nil &&
        self.range(of: "[0-9]", options: .regularExpression) != nil &&
        self.range(of: "[!@#$%^&*]", options: .regularExpression) != nil
    }
}

extension String {
    func chunked(into size: Int) -> [String] {
        var start = startIndex
        var results: [String] = []

        while start < endIndex {
            let end = index(start, offsetBy: size, limitedBy: endIndex) ?? endIndex
            results.append(String(self[start..<end]))
            start = end
        }

        return results
    }
    
    func trimmingRightSpaces() -> String {
        guard let index = self.lastIndex(where: { !$0.isWhitespace }) else {
            return ""
        }
        return String(self[...index])
    }
}

extension String {
    var trimmedOrNil: String? {
        let t = trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}

extension String {
    
    func mergedTime(into baseDate: Date) -> Date? {
        guard let sourceDate = Self.isoDate(from: self) else { return nil }
        
        let calendar = Calendar.current
        let baseComponents = calendar.dateComponents([.year, .month, .day], from: baseDate)
        let timeComponents = calendar.dateComponents([.hour, .minute, .second], from: sourceDate)
        
        var merged = DateComponents()
        merged.year = baseComponents.year
        merged.month = baseComponents.month
        merged.day = baseComponents.day
        merged.hour = timeComponents.hour
        merged.minute = timeComponents.minute
        merged.second = timeComponents.second
        
        return calendar.date(from: merged)
    }
    
    private static func isoDate(from value: String) -> Date? {
        let formatterWithFraction = ISO8601DateFormatter()
        formatterWithFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        
        return formatterWithFraction.date(from: value) ?? formatter.date(from: value)
    }
}

extension String {
    var normalizedForSearch: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }
}
