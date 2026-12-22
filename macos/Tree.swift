import Cocoa
import IOKit
import WebKit

let test = CommandLine.arguments.contains("--test")
let app = NSApplication.shared
let html = try! String(
  contentsOf: Bundle.main.url(forResource: "Tree", withExtension: "html")!, encoding: .utf8)
let hid = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOHIDSystem"))
func idle() -> Double {
  guard hid != 0,
    let n = IORegistryEntryCreateCFProperty(hid, "HIDIdleTime" as CFString, kCFAllocatorDefault, 0)?
      .takeRetainedValue() as? NSNumber
  else { return 0 }
  return n.doubleValue / 1e9
}
class Saver: NSObject, NSApplicationDelegate {
  var windows = [NSWindow]()
  var timer: Timer?
  var started = Date()
  var checked = 0
  var active = true
  var awake = true
  var locked = false
  func applicationDidFinishLaunching(_ note: Notification) {
    let nc = NSWorkspace.shared.notificationCenter
    for n in [
      NSWorkspace.screensDidSleepNotification, NSWorkspace.willSleepNotification,
      NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.screensDidWakeNotification,
      NSWorkspace.didWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification,
    ] {
      nc.addObserver(self, selector: #selector(change(_:)), name: n, object: nil)
    }
    for n in ["com.apple.screenIsLocked", "com.apple.screenIsUnlocked"] {
      DistributedNotificationCenter.default().addObserver(
        self, selector: #selector(change(_:)), name: Notification.Name(n), object: nil)
    }
    NotificationCenter.default.addObserver(
      self, selector: #selector(change(_:)),
      name: NSApplication.didChangeScreenParametersNotification, object: nil)
    started = Date()
    if test {
      print("HID", hid, idle(), "screens", NSScreen.screens.count)
      precondition(hid != 0)
    }
    schedule()
  }
  @objc func change(_ n: Notification) {
    switch n.name {
    case NSWorkspace.sessionDidResignActiveNotification: active = false
    case NSWorkspace.sessionDidBecomeActiveNotification: active = true
    case NSWorkspace.willSleepNotification, NSWorkspace.screensDidSleepNotification: awake = false
    case NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification: awake = true
    case Notification.Name("com.apple.screenIsLocked"): locked = true
    case Notification.Name("com.apple.screenIsUnlocked"): locked = false
    default: break
    }
    hide()
  }
  func schedule() {
    timer?.invalidate()
    let interval = test || !windows.isEmpty ? 0.08 : 1.0
    timer = Timer.scheduledTimer(
      timeInterval: interval, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
  }
  func hide() {
    guard !windows.isEmpty else { return }
    for w in windows {
      w.orderOut(nil)
      w.contentView = nil
    }
    windows.removeAll()
    NSCursor.setHiddenUntilMouseMoves(false)
    schedule()
  }
  @objc func tick() {
    let elapsed = Date().timeIntervalSince(started)
    let age = test ? (elapsed < 0.25 ? 299.0 : elapsed < 4 ? 300.0 : 0.0) : idle()
    if !active || !awake || locked || age < 300 {
      hide()
      if test && elapsed >= 4 {
        print("Dismissed", windows.count, "rendered", checked)
        exit(checked == NSScreen.screens.count && checked > 0 ? 0 : 1)
      }
      return
    }
    guard windows.isEmpty else { return }
    for screen in NSScreen.screens {
      let w = NSWindow(
        contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
      w.setFrame(screen.frame, display: false)
      w.isReleasedWhenClosed = false
      w.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
      w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
      w.backgroundColor = NSColor(srgbRed: 6 / 255, green: 14 / 255, blue: 30 / 255, alpha: 1)
      let config = WKWebViewConfiguration()
      config.websiteDataStore = .nonPersistent()
      let web = WKWebView(
        frame: NSRect(origin: .zero, size: screen.frame.size), configuration: config)
      web.underPageBackgroundColor = w.backgroundColor
      w.contentView = web
      web.loadHTMLString(html, baseURL: nil)
      windows.append(w)
      w.orderFrontRegardless()
      if test {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
          web.evaluateJavaScript("[el.width,el.height,last,controls.hidden].join(',')") { v, e in
            print(screen.localizedName, w.frame, v ?? "failed", e as Any)
            if let s = v as? String, s.hasSuffix("true"),
              (Double(s.split(separator: ",")[2]) ?? 0) > 0 && w.isVisible
            {
              self.checked += 1
            }
          }
        }
      }
    }
    NSCursor.setHiddenUntilMouseMoves(true)
    schedule()
  }
}
let saver = Saver()
app.setActivationPolicy(.accessory)
app.delegate = saver
app.run()
