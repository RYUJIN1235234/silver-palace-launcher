import SwiftUI

/// 처음 실행할 때 언어를 고른 다음 한 번 물어요: 추천 설정으로 바로 시작(빠른 설정)할지, 중요한 설정을 직접 고를지(커스텀 설정).
/// 언어를 처음 고를 때 needSetupMode를 켜 두고(FirstRunLanguage), 여기서 답하면 꺼요. 이미 쓰던 사람에게는 묻지 않아요.
struct SetupModePicker: View {
    @ObservedObject var r: Runner
    let done: () -> Void
    @State private var custom = false
    @State private var pickCustom = false
    @AppStorage("autoUpdateInstall") private var autoUpdateInstall = true   // Runner.autoInstallKey
    @AppStorage("menuBarIcon") private var menuBarIcon = true
    private let accent = Color(red: 0.96, green: 0.88, blue: 0.7)

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                if custom { customPage } else { choicePage }
            }
            .frame(width: custom ? 540 : 440)
            .foregroundStyle(.white)
            .background(Color(white: 0.115), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.white.opacity(0.08)))
            .shadow(color: .black.opacity(0.5), radius: 24, y: 8)
        }
        .environment(\.colorScheme, .dark)
        // 새로 설치하는 사람은 tpshell을 끈 채로 시작해요 (사용자 결정 2026-12-14: 꺼도 게임이 켜졌고, 켜면 계정 정지 위험 안내가 붙어요).
        // 이미 쓰던 사람의 값은 건드리지 않아요 (이 화면은 새로 설치할 때만 떠요). 커스텀 설정에서 다시 켤 수 있어요.
        .onAppear { if !UserDefaults.standard.bool(forKey: "setupTpshellOff") {
            UserDefaults.standard.set(true, forKey: "setupTpshellOff")
            r.toggle("tpshell").wrappedValue = false
        } }
    }

    var choicePage: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("설정").font(.system(size: 15, weight: .bold)).padding(.bottom, 10)
            choice("빠른 설정", "권장값 그대로", on: !pickCustom) { pickCustom = false }
            choice("커스텀 설정", "직접 고르기", on: pickCustom) { pickCustom = true }
            HStack {
                Spacer()
                Button("계속") { if pickCustom { custom = true } else { done() } }
                    .keyboardShortcut(.defaultAction).controlSize(.large)
            }
            .padding(.top, 14)
        }
        .padding(20)
    }

    func choice(_ title: LocalizedStringKey, _ detail: LocalizedStringKey, on: Bool, pick: @escaping () -> Void) -> some View {
        Button(action: pick) {
            HStack(spacing: 10) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 15)).foregroundStyle(on ? accent : .white.opacity(0.5))
                Text(title).font(.system(size: 14))
                Spacer(minLength: 12)
                Text(detail).font(.system(size: 12)).foregroundStyle(.white.opacity(0.5))
            }
            .frame(height: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusable(false)
    }

    var customPage: some View {
        VStack(spacing: 0) {
            Text("커스텀 설정").font(.system(size: 15, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, 16)
            Form {
                Section {
                    // Wine이 이미 깔려 있으면 그 자리에서 바꿔 끼우고, 아직이면 설정만 바꿔서 처음 준비할 때 그 판을 받아요
                    Picker("Wine 종류", selection: Binding(get: { r.status["runtime_flavor"] ?? r.settings["runtime_flavor"] ?? "standard" },
                                                      set: { v in
                    if r.wineReady { r.setRuntimeFlavor(v) } else { r.status["runtime_flavor"] = v; r.binding("runtime_flavor", quiet: true).wrappedValue = v }
                })) {
                        Text("기본").tag("standard"); Text("저사양").tag("lite")
                    }
                    Toggle("MetalFX 업스케일러 (DLSS)", isOn: r.toggle("metalfx"))
                    Toggle(isOn: r.toggle("tpshell")) {
                        Text("tpshell 호환 처리 (실버 와인)")
                        Text("켜면 계정이 정지될 수 있어요")
                    }
                    Picker("버튼 그림", selection: r.binding("pad_icons", quiet: true)) {
                        Text("게임 기본").tag("game"); Text(verbatim: "PlayStation").tag("ps"); Text(verbatim: "Xbox").tag("xbox")
                    }
                }
                Section {
                    Toggle("게임 창이 뜨면 공식 실행기 끄기", isOn: r.toggle("launcher_close"))
                    Toggle("런처를 열면 공식 실행기 미리 켜 두기", isOn: r.toggle("launcher_warm"))
                    Toggle("새 버전을 알아서 설치", isOn: $autoUpdateInstall)
                    Toggle("메뉴 막대에 아이콘 보이기", isOn: $menuBarIcon)
                }
            }
            .formStyle(.grouped).toggleStyle(.switch).controlSize(.small)
            .scrollContentBackground(.hidden)
            .foregroundStyle(Color(nsColor: .labelColor))
            .frame(height: 384)
            HStack {
                Button("뒤로") { custom = false }
                Spacer()
                Button("완료") { done() }.keyboardShortcut(.defaultAction)
            }
            .controlSize(.large)
            .padding(.horizontal, 20).padding(.bottom, 16)
        }
    }
}

/// 언어를 고른 뒤(앱이 다시 켜졌어도) 빠른/커스텀 설정을 한 번 물어요
struct FirstRunSetup: ViewModifier {
    @ObservedObject var r: Runner
    @AppStorage("needSetupMode") private var need = false
    @AppStorage(AppLanguage.chosenKey) private var chosen: String?
    func body(content: Content) -> some View {
        content.overlay {
            if need && chosen != nil { SetupModePicker(r: r) { need = false } }
        }
    }
}

extension View {
    func firstRunSetup(_ r: Runner) -> some View { modifier(FirstRunSetup(r: r)) }
}
