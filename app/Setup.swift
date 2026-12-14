import SwiftUI

/// 처음 실행할 때 언어를 고른 다음 한 번 물어요: 추천 설정으로 바로 시작(빠른 설정)할지, 중요한 설정을 직접 고를지(커스텀 설정).
/// 언어를 처음 고를 때 needSetupMode를 켜 두고(FirstRunLanguage), 여기서 답하면 꺼요. 이미 쓰던 사람에게는 묻지 않아요.
struct SetupModePicker: View {
    @ObservedObject var r: Runner
    let done: () -> Void
    @State private var custom = false
    @AppStorage("autoUpdateInstall") private var autoUpdateInstall = true   // Runner.autoInstallKey
    @AppStorage("menuBarIcon") private var menuBarIcon = true
    private let accent = Color(red: 0.96, green: 0.88, blue: 0.7)

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                if custom { customPage } else { choicePage }
            }
            .padding(24)
            .frame(width: 520)
            .foregroundStyle(.white)
            .background(Color(red: 0.13, green: 0.115, blue: 0.19), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.12)))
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
        VStack(alignment: .leading, spacing: 12) {
            Text("어떻게 시작할까요?").font(.system(size: 20, weight: .bold))
            Text("설정은 나중에 설정 창에서 언제든 바꿀 수 있어요.")
                .font(.system(size: 12)).foregroundStyle(.white.opacity(0.7))
            option("bolt.fill", "빠른 설정", "추천 설정으로 바로 시작해요. 처음이라면 이걸 고르세요.") { done() }
            option("slider.horizontal.3", "커스텀 설정", "Wine 종류, MetalFX, 안티치트 호환, 공식 실행기, 업데이트, 컨트롤러 설정을 직접 골라요.") {
                custom = true
            }
        }
    }

    func option(_ icon: String, _ title: LocalizedStringKey, _ detail: LocalizedStringKey, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.system(size: 20)).foregroundStyle(accent).frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 15, weight: .semibold))
                    Text(detail).font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.4))
            }
            .padding(14)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
            .contentShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    var customPage: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("커스텀 설정").font(.system(size: 20, weight: .bold))
            LabeledContent("Wine 종류") {
                // Wine이 이미 깔려 있으면 그 자리에서 바꿔 끼우고, 아직이면 설정만 바꿔서 처음 준비할 때 그 판을 받아요
                Picker("Wine 종류", selection: Binding(get: { r.status["runtime_flavor"] ?? r.settings["runtime_flavor"] ?? "standard" },
                                                      set: { v in
                    if r.wineReady { r.setRuntimeFlavor(v) } else { r.status["runtime_flavor"] = v; r.binding("runtime_flavor", quiet: true).wrappedValue = v }
                })) {
                    Text("기본").tag("standard"); Text("저사양").tag("lite")
                }.pickerStyle(.segmented).labelsHidden().frame(width: 180)
            }
            note("저사양은 게임에 덜 쓰는 부분을 덜어 낸 가벼운 판이라 사양이 낮은 맥에서 더 가볍게 돌아요. 바꾸면 게임과 공식 실행기를 끈 뒤에 Wine을 그 자리에서 바꿔 끼우고, 문제가 있으면 언제든 기본으로 돌아갈 수 있어요.")
            Toggle("MetalFX 업스케일러 (DLSS)", isOn: r.toggle("metalfx"))
            Toggle("tpshell 호환 처리 (실버 와인)", isOn: r.toggle("tpshell"))
            note("켜면 텐센트 보호 셸이 찾는 ntdll 함수 두 개 대신 쓸 함수를 넘겨줘요. ACE가 이를 변조로 보면 계정이 정지될 수 있어요.")
            Toggle("게임 창이 뜨면 공식 실행기 끄기", isOn: r.toggle("launcher_close"))
            Toggle("런처를 열면 공식 실행기 미리 켜 두기", isOn: r.toggle("launcher_warm"))
            Toggle("새 버전을 알아서 설치", isOn: $autoUpdateInstall)
            Toggle("메뉴 막대에 아이콘 보이기", isOn: $menuBarIcon)
            LabeledContent("버튼 그림") {
                Picker("버튼 그림", selection: r.binding("pad_icons", quiet: true)) {
                    Text("게임 기본").tag("game"); Text(verbatim: "PlayStation").tag("ps"); Text(verbatim: "Xbox").tag("xbox")
                }.pickerStyle(.segmented).labelsHidden().frame(width: 280)
            }
            HStack {
                Button("뒤로") { custom = false }
                Spacer()
                Button("완료") { done() }.keyboardShortcut(.defaultAction)
            }
            .padding(.top, 4)
        }
        .font(.system(size: 13))
    }

    func note(_ t: LocalizedStringKey) -> some View {
        Text(t).font(.system(size: 11)).foregroundStyle(.white.opacity(0.55)).fixedSize(horizontal: false, vertical: true)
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
