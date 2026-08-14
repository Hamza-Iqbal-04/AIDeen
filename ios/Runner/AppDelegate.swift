import Flutter
import UIKit
import Darwin

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let controller = window?.rootViewController as? FlutterViewController {
      setupSystemMonitorChannel(controller: controller)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let controller = window?.rootViewController as? FlutterViewController {
      setupSystemMonitorChannel(controller: controller)
    }
  }

  private func setupSystemMonitorChannel(controller: FlutterViewController) {
    let channel = FlutterMethodChannel(name: "private_tavern/system_monitor", binaryMessenger: controller.binaryMessenger)
    channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard let self = self else { return }
      if call.method == "getSystemResourceMetrics" {
        result(self.getSystemResourceMetrics())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func getSystemResourceMetrics() -> [String: Any] {
    var residentMemoryBytes: Int64 = 0
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
        task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
      }
    }
    if kerr == KERN_SUCCESS {
      residentMemoryBytes = Int64(info.resident_size)
    }

    var availableMemoryBytes: Int64 = 0
    if #available(iOS 13.0, *) {
      availableMemoryBytes = Int64(os_proc_available_memory())
    }

    let physicalMemoryBytes = Int64(ProcessInfo.processInfo.physicalMemory)
    let thermalState = ProcessInfo.processInfo.thermalState.rawValue

    return [
      "residentMemoryBytes": residentMemoryBytes,
      "availableMemoryBytes": availableMemoryBytes,
      "physicalMemoryBytes": physicalMemoryBytes,
      "thermalState": thermalState
    ]
  }
}
