//
//  Date.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 28.04.2026.
//

import Foundation

extension Date {
    
    func mergedTime(into baseDate: Date) -> Date {
        let calendar = Calendar.current
        
        let timeComponents = calendar.dateComponents([.hour, .minute, .second], from: self)
        var baseComponents = calendar.dateComponents([.year, .month, .day], from: baseDate)
        
        baseComponents.hour = timeComponents.hour
        baseComponents.minute = timeComponents.minute
        baseComponents.second = timeComponents.second
        
        return calendar.date(from: baseComponents) ?? baseDate
    }
}
