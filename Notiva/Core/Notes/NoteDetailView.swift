//
//  NoteDetailView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import PhotosUI
import SwiftData

struct NoteDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel: NoteDetailViewModel
    @FocusState private var focusedField: NoteDetailField?

    @State private var isShowingStyleSheet = false
    @State private var isShowingDiscardAlert = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    @State private var showSavedIndicator = false
    @State private var savedIndicatorTask: Task<Void, Never>?

    @State private var isShowingMetadataEditor = false

    init(
        note: Note
    ) {
        _viewModel = StateObject(wrappedValue: NoteDetailViewModel(note: note))
    }

    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            editorContent

            bottomToolbar
            
            if showSavedIndicator {
                savedIndicator
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    handleBackTapped()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(ColorConstants.primaryText)
//                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier("note.detail.back")
            }

            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    isShowingStyleSheet = true
                } label: {
                    Image(systemName: "textformat")
                        
                }

                Button {
                    isShowingMetadataEditor = true
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(ColorConstants.primaryText)
                }
                .accessibilityIdentifier("note.detail.edit")

                if !viewModel.isAutoSaveEnabled {
                    Button {
                        saveAndDismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(ColorConstants.accent)
                            .clipShape(Circle())
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .sheet(isPresented: $isShowingMetadataEditor) {
            NoteEditorView(note: viewModel.note) { draft in
                NotesViewModel().saveNote(draft, context: modelContext)
            }
        }
        .sheet(isPresented: $isShowingStyleSheet) {
            NoteStyleSheetView(
                selectedTextStyle: $viewModel.selectedTextStyle,
                selectedTextColor: $viewModel.selectedTextColor,
                isAutoSaveEnabled: $viewModel.isAutoSaveEnabled
            ) {
                viewModel.markAsChanged()
                autoSaveIfNeeded()
            }
            .presentationDetents([.height(360)])
            .presentationCornerRadius(30)
            .presentationDragIndicator(.visible)
        }
        .photosPicker(
            isPresented: Binding(
                get: {
                    selectedPhotoItem != nil
                },
                set: { newValue in
                    if !newValue {
                        selectedPhotoItem = nil
                    }
                }
            ),
            selection: $selectedPhotoItem,
            matching: .images
        )
        .onChange(of: selectedPhotoItem) { _, newValue in
            guard newValue != nil else {
                return
            }

            Task {
                await handleSelectedPhoto()
            }
        }
        .alert(String(localized: "notes.editor.discard.title"), isPresented: $isShowingDiscardAlert) {
            Button(String(localized: "notes.editor.discard.confirm"), role: .destructive) {
                viewModel.discardChanges()
                dismiss()
            }

            Button(String(localized: "common.cancel"), role: .cancel) {}
        } message: {
            Text("notes.editor.discard.message")
        }
        .alert(String(localized: "common.error"), isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button(String(localized: "common.ok")) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? String(localized: "common.unknownError"))
        }
        .onAppear {
            focusedField = .content
        }
    }

    private var editorContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                titleSection
                contentSection

                if !viewModel.imageFileNames.isEmpty {
                    imageSection
                }

                Spacer(minLength: 120)
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 120)
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.title)
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)
                .lineLimit(3)

            if !viewModel.metaText.isEmpty {
                Text(viewModel.metaText)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(ColorConstants.divider)
                .frame(height: 1)
        }
    }

    private var contentSection: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $viewModel.content)
                .accessibilityIdentifier("note.detail.content")
                .font(viewModel.selectedTextStyle.fontName)
                .foregroundStyle(viewModel.selectedTextColor.color)
                .focused($focusedField, equals: .content)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 460)
                .onChange(of: viewModel.content) { _, _ in
                    viewModel.markAsChanged()
                    autoSaveIfNeeded()
                }

            if viewModel.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("notes.editor.content.placeholder")
                    .font(viewModel.selectedTextStyle.fontName)
                    .foregroundStyle(ColorConstants.tertiaryText)
                    .padding(.top, 8)
                    .padding(.leading, 4)
                    .allowsHitTesting(false)
            }
        }
    }

    private var imageSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.imageFileNames, id: \.self) { fileName in
                    ZStack(alignment: .topTrailing) {
                        NoteImageThumbnailView(fileName: fileName)

                        Button {
                            viewModel.removeImage(fileName)
                            autoSaveIfNeeded()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(ColorConstants.danger)
                                .background(Color.white.clipShape(Circle()))
                        }
                        .offset(x: 6, y: -6)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    private var savedIndicator: some View {
        VStack {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 12, weight: .semibold))

                Text("notes.editor.saved")
                    .font(FontConstants.caption)
            }
            .foregroundStyle(ColorConstants.success)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(ColorConstants.success.opacity(0.2), lineWidth: 1)
            }
            .transition(.move(edge: .top).combined(with: .opacity))

            Spacer()
        }
        .padding(.top, 10)
    }

    private var bottomToolbar: some View {
        VStack {
            Spacer()

            HStack(spacing: 22) {
                toolbarButton(icon: "wand.and.stars") {
                    isShowingStyleSheet = true
                }

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(ColorConstants.secondaryText)
                }

                toolbarButton(icon: "camera") {}

                toolbarButton(icon: "textformat") {
                    isShowingStyleSheet = true
                }

                toolbarButton(icon: "keyboard.chevron.compact.down") {
                    focusedField = nil
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)
        }
    }

    private func toolbarButton(icon: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .buttonStyle(.plain)
    }

    private func handleBackTapped() {
        if viewModel.isAutoSaveEnabled {
            saveAndDismiss()
            return
        }

        if viewModel.hasUnsavedChanges {
            isShowingDiscardAlert = true
        } else {
            dismiss()
        }
    }

    private func saveAndDismiss() {
        guard viewModel.canSave else {
            dismiss()
            return
        }

        if viewModel.save(context: modelContext) {
            dismiss()
        }
    }

    private func autoSaveIfNeeded() {
        guard viewModel.isAutoSaveEnabled, viewModel.canSave else {
            return
        }

        if viewModel.save(context: modelContext) {
            showSavedFeedback()
        }
    }
    
    private func showSavedFeedback() {
        savedIndicatorTask?.cancel()

        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
            showSavedIndicator = true
        }

        savedIndicatorTask = Task {
            do { try await Task.sleep(nanoseconds: 1_200_000_000) }
            catch { return }

            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) {
                    showSavedIndicator = false
                }
            }
        }
    }

    private func handleSelectedPhoto() async {
        guard let selectedPhotoItem else {
            return
        }

        await viewModel.saveImage(from: selectedPhotoItem)
        autoSaveIfNeeded()
        self.selectedPhotoItem = nil
    }
}

private enum NoteDetailField {
    case content
}
