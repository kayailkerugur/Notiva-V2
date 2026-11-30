//
//  CalendarView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = CalendarViewModel()
    
    @State private var selectedTaskList: TaskList?
    @State private var selectedTask: TaskItem?
    
    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()
            
            content
        }
        .navigationTitle(String(localized: "calendar.title"))
        .navigationDestination(item: $selectedTaskList) { list in
            TaskListDetailView(taskList: list)
        }
        .alert(
            String(localized: "common.error"),
            isPresented: Binding(
                get: {
                    viewModel.errorMessage != nil
                },
                set: { newValue in
                    if !newValue {
                        viewModel.clearError()
                    }
                }
            )
        ) {
            Button(String(localized: "common.ok")) {
                viewModel.clearError()
            }
        } message: {
            Text(viewModel.errorMessage ?? String(localized: "common.unknownError"))
        }
        .task {
            viewModel.loadCalendarItems(context: modelContext)
        }
        .onAppear {
            viewModel.loadCalendarItems(context: modelContext)
        }
    }
    
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                calendarSection
                filterSection
                selectedDaySection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
    }
    
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("calendar.header.title")
                    .font(FontConstants.title2)
                    .foregroundStyle(ColorConstants.primaryText)
                
                Text("calendar.header.description")
                    .font(FontConstants.subheadline)
                    .foregroundStyle(ColorConstants.secondaryText)
            }
            
            monthHeader
            
            weekDaysHeader
            
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
                spacing: 10
            ) {
                ForEach(viewModel.monthDays) { day in
                    calendarDayCell(day)
                }
            }
        }
        .padding(18)
        .notivaCard()
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(CalendarFilter.allCases) { filter in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            viewModel.selectedFilter = filter
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 13, weight: .semibold))

                            Text(filter.title)
                                .font(FontConstants.subheadline)
                        }
                        .foregroundStyle(
                            viewModel.selectedFilter == filter
                            ? Color.white
                            : ColorConstants.secondaryText
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            Capsule()
                                .fill(
                                    viewModel.selectedFilter == filter
                                    ? ColorConstants.accent
                                    : ColorConstants.cardBackground
                                )
                        )
                        .overlay {
                            Capsule()
                                .stroke(
                                    viewModel.selectedFilter == filter
                                    ? ColorConstants.accent
                                    : ColorConstants.border,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var selectedDaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.currentSectionTitle)
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)
                
                Spacer()
                
                Text(String(format: String(localized: "calendar.items.count"), viewModel.filteredItems.count))
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
            }
            
            if viewModel.filteredItems.isEmpty {
                emptyState
                    .padding(.top, 24)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.filteredItems) { item in
                        CalendarItemRowView(item: item)
                            .onTapGesture {
                                handleItemTap(item)
                            }
                    }
                }
            }
        }
    }
    
    private func handleItemTap(_ item: CalendarDayItem) {
        switch item.type {
        case .taskList:
            if let listId = item.taskListId {
                let descriptor = FetchDescriptor<TaskList>(
                    predicate: #Predicate { $0.id == listId }
                )

                if let list = try? modelContext.fetch(descriptor).first {
                    selectedTaskList = list
                }
            }

        case .task:
            if let listId = item.taskListId {
                let descriptor = FetchDescriptor<TaskList>(
                    predicate: #Predicate { $0.id == listId }
                )

                if let list = try? modelContext.fetch(descriptor).first {
                    selectedTaskList = list
                }
            }
        }
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                String(localized: "calendar.empty.title"),
                systemImage: "calendar"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text("calendar.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    viewModel.goToPreviousMonth()
                }
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()

            VStack(spacing: 2) {
                Text(viewModel.displayedMonthTitle)
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)

                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        viewModel.goToToday()
                    }
                } label: {
                    Text("calendar.today")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.accent)
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    viewModel.goToNextMonth()
                }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }
    
    private var weekDaysHeader: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
            spacing: 8
        ) {
            ForEach(viewModel.weekDaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    private func calendarDayCell(_ day: CalendarMonthDay) -> some View {
        let isSelected = Calendar.current.isDate(day.date, inSameDayAs: viewModel.selectedDate)
        let isToday = Calendar.current.isDateInToday(day.date)
        
        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                viewModel.selectedDate = day.date
            }
        } label: {
            VStack(spacing: 4) {
                Text("\(Calendar.current.component(.day, from: day.date))")
                    .font(FontConstants.caption)
                    .foregroundStyle(dayTextColor(isSelected: isSelected, isCurrentMonth: day.isCurrentMonth))
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .fill(isSelected ? ColorConstants.accent : Color.clear)
                    )
                    .overlay {
                        if isToday && !isSelected {
                            Circle()
                                .stroke(ColorConstants.accent, lineWidth: 1)
                        }
                    }
                
                Circle()
                    .fill(dayDotColor(for: day.date))
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .opacity(day.isCurrentMonth ? 1 : 0.35)
        }
        .buttonStyle(.plain)
    }
    
    private func dayDotColor(for date: Date) -> Color {
        let itemsForDay = viewModel.items.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }

        if itemsForDay.contains(where: { $0.isOverdue }) {
            return ColorConstants.danger
        }

        if !itemsForDay.isEmpty {
            return ColorConstants.accent
        }

        return .clear
    }
    
    private func dayTextColor(isSelected: Bool, isCurrentMonth: Bool) -> Color {
        if isSelected {
            return .white
        }
        
        if !isCurrentMonth {
            return ColorConstants.tertiaryText
        }
        
        return ColorConstants.primaryText
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: [
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
