// Helper for macos-text.sh.
//   macos-input                 print the current keyboard input source id
//   macos-input source <id>     select an input source, so an active input
//                               method (for example pinyin) cannot swallow keys
//   macos-input click <x> <y>   post a left mouse click at screen point x,y
//   macos-input rightclick <x> <y>  post a right mouse click at screen point x,y
//   macos-input ctrlclick <x> <y>   post a control-modified left click (a context menu click) at x,y
//   macos-input scroll <x> <y> <dy>  post a scroll-wheel event of dy pixels at x,y
//   macos-input type <text>     post one key down/up pair carrying the UTF-16
//                               text as a Unicode string (System Events
//                               `keystroke` turns non-ASCII text into the "a" key)
import Carbon
import Foundation

func idOf(_ s: TISInputSource) -> String {
  guard let p = TISGetInputSourceProperty(s, kTISPropertyInputSourceID) else { return "" }
  return Unmanaged<CFString>.fromOpaque(p).takeUnretainedValue() as String
}

let args = CommandLine.arguments
if args.count == 1 {
  print(idOf(TISCopyCurrentKeyboardInputSource().takeRetainedValue()))
} else if args.count == 3 && args[1] == "source" {
  let filter = [kTISPropertyInputSourceID as String: args[2]] as CFDictionary
  let list = (TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource]) ?? []
  guard let source = list.first else {
    FileHandle.standardError.write("input source not found: \(args[2])\n".data(using: .utf8)!)
    exit(1)
  }
  exit(TISSelectInputSource(source) == 0 ? 0 : 1)
} else if args.count == 4 && args[1] == "click" {
  guard let x = Double(args[2]), let y = Double(args[3]) else { exit(2) }
  let p = CGPoint(x: x, y: y)
  let source = CGEventSource(stateID: .combinedSessionState)
  CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cgSessionEventTap)
  usleep(100_000)
  for (type, _) in [(CGEventType.leftMouseDown, 0), (CGEventType.leftMouseUp, 1)] {
    guard let e = CGEvent(mouseEventSource: source, mouseType: type, mouseCursorPosition: p, mouseButton: .left) else { exit(1) }
    e.post(tap: .cgSessionEventTap)
    usleep(50_000)
  }
} else if args.count == 4 && args[1] == "rightclick" {
  guard let x = Double(args[2]), let y = Double(args[3]) else { exit(2) }
  let p = CGPoint(x: x, y: y)
  let source = CGEventSource(stateID: .combinedSessionState)
  CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .right)?.post(tap: .cgSessionEventTap)
  usleep(150_000)
  for type in [CGEventType.rightMouseDown, CGEventType.rightMouseUp] {
    guard let e = CGEvent(mouseEventSource: source, mouseType: type, mouseCursorPosition: p, mouseButton: .right) else { exit(1) }
    e.post(tap: .cgSessionEventTap)
    usleep(60_000)
  }
} else if args.count == 4 && args[1] == "ctrlclick" {
  guard let x = Double(args[2]), let y = Double(args[3]) else { exit(2) }
  let p = CGPoint(x: x, y: y)
  let source = CGEventSource(stateID: .combinedSessionState)
  CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cgSessionEventTap)
  usleep(150_000)
  for type in [CGEventType.leftMouseDown, CGEventType.leftMouseUp] {
    guard let e = CGEvent(mouseEventSource: source, mouseType: type, mouseCursorPosition: p, mouseButton: .left) else { exit(1) }
    e.flags = .maskControl
    e.post(tap: .cgSessionEventTap)
    usleep(60_000)
  }
} else if args.count == 5 && args[1] == "scroll" {
  guard let x = Double(args[2]), let y = Double(args[3]), let dy = Int32(args[4]) else { exit(2) }
  let p = CGPoint(x: x, y: y)
  let source = CGEventSource(stateID: .combinedSessionState)
  CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cgSessionEventTap)
  usleep(100_000)
  for _ in 0..<3 {
    guard let e = CGEvent(scrollWheelEvent2Source: source, units: .pixel, wheelCount: 1, wheel1: dy, wheel2: 0, wheel3: 0) else { exit(1) }
    e.location = p
    e.post(tap: .cgSessionEventTap)
    usleep(50_000)
  }
} else if args.count == 3 && args[1] == "type" {
  let units = Array(args[2].utf16)
  let source = CGEventSource(stateID: .combinedSessionState)
  for down in [true, false] {
    guard let e = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: down) else { exit(1) }
    e.flags = []
    e.keyboardSetUnicodeString(stringLength: units.count, unicodeString: units)
    e.post(tap: .cgSessionEventTap)
    usleep(20_000)
  }
} else {
  FileHandle.standardError.write("usage: macos-input [source <id> | type <text> | click <x> <y> | scroll <x> <y> <dy>]\n".data(using: .utf8)!)
  exit(2)
}
