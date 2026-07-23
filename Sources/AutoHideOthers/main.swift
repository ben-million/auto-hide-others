import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private enum DefaultsKey {
        static let isEnabled = "isEnabled"
    }

    private let workspace = NSWorkspace.shared
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var toggleMenuItem: NSMenuItem!
    private var isEnabled: Bool

    override init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: DefaultsKey.isEnabled) == nil {
            isEnabled = true
        } else {
            isEnabled = defaults.bool(forKey: DefaultsKey.isEnabled)
        }
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        configureMenuBarItem()

        workspace.notificationCenter.addObserver(
            self,
            selector: #selector(applicationDidActivate(_:)),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )

        if let frontmostApplication = workspace.frontmostApplication {
            hideOtherApplications(keeping: frontmostApplication)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        workspace.notificationCenter.removeObserver(self)
    }

    private func configureMenuBarItem() {
        let menu = NSMenu()

        toggleMenuItem = NSMenuItem(
            title: "Hide Others Automatically",
            action: #selector(toggleAutomaticHiding),
            keyEquivalent: ""
        )
        toggleMenuItem.target = self
        menu.addItem(toggleMenuItem)
        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit Auto Hide Others",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        updateMenuBarItem()
    }

    private func updateMenuBarItem() {
        toggleMenuItem.state = isEnabled ? .on : .off

        guard let button = statusItem.button else { return }
        let symbolName = isEnabled ? "rectangle.on.rectangle" : "pause.circle"
        let description = isEnabled ? "Auto Hide Others is on" : "Auto Hide Others is paused"

        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: description) {
            image.isTemplate = true
            button.image = image
            button.title = ""
        } else {
            button.image = nil
            button.title = isEnabled ? "1" : "Ⅱ"
        }
        button.toolTip = description
    }

    @objc
    private func toggleAutomaticHiding() {
        isEnabled.toggle()
        UserDefaults.standard.set(isEnabled, forKey: DefaultsKey.isEnabled)
        updateMenuBarItem()

        if isEnabled, let frontmostApplication = workspace.frontmostApplication {
            hideOtherApplications(keeping: frontmostApplication)
        }
    }

    @objc
    private func quit() {
        NSApp.terminate(nil)
    }

    @objc
    private func applicationDidActivate(_ notification: Notification) {
        guard
            let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey]
                as? NSRunningApplication
        else {
            return
        }

        hideOtherApplications(keeping: application)
    }

    private func hideOtherApplications(keeping activeApplication: NSRunningApplication) {
        guard
            isEnabled,
            activeApplication.activationPolicy == .regular,
            workspace.frontmostApplication?.isEqual(activeApplication) == true
        else {
            return
        }

        for application in workspace.runningApplications {
            guard workspace.frontmostApplication?.isEqual(activeApplication) == true else {
                return
            }

            guard
                application.activationPolicy == .regular,
                !application.isEqual(activeApplication),
                !application.isHidden
            else {
                continue
            }

            _ = application.hide()
        }
    }
}

@main
@MainActor
struct AutoHideOthers {
    static func main() {
        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate

        withExtendedLifetime(delegate) {
            application.run()
        }
    }
}
