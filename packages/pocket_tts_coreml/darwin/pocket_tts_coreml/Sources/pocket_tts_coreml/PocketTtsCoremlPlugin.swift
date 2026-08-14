import Flutter
import UIKit
import FluidAudio

public class PocketTtsCoremlPlugin: NSObject, FlutterPlugin {
  private var manager: PocketTtsManager?
  private var baseDirectory: URL?
  private var channel: FlutterMethodChannel?
  
  public override init() {
    super.init()
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "pocket_tts_coreml", binaryMessenger: registrar.messenger())
    let instance = PocketTtsCoremlPlugin()
    instance.channel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
  }
  
  private func logToDart(_ message: String) {
      DispatchQueue.main.async {
          self.channel?.invokeMethod("nativeLog", arguments: message)
      }
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    print("[PocketTtsCoremlPlugin Swift] handle() called with method: \(call.method)")
    switch call.method {
    case "initialize":
      initializeManager(result: result)
    case "getAvailableVoices":
      getAvailableVoices(result: result)
    case "validateVoice":
      validateVoice(call: call, result: result)
    case "synthesize":
      synthesize(call: call, result: result)
    case "deleteVoice":
      deleteVoice(call: call, result: result)
    case "getConstantsBinDirectory":
      getConstantsBinDirectory(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
  
  private func initializeManager(result: @escaping FlutterResult) {
    logToDart("BEGIN initialize")
    Task { @MainActor in
      do {
        logToDart("Resolved Application Support path")
        let fileManager = FileManager.default
        let appSupportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        
        logToDart("Creating PocketTtsManager")
        self.baseDirectory = appSupportURL
        self.manager = PocketTtsManager(directory: appSupportURL)
        guard let manager = self.manager else {
            logToDart("Error: self.manager is nil after instantiation")
            result(FlutterError(code: "INIT_FAILED", message: "Failed to initialize manager", details: nil))
            return
        }
        logToDart("Created PocketTtsManager successfully")
        
        let constantsBinURL = appSupportURL
            .appendingPathComponent("Models")
            .appendingPathComponent("pocket-tts")
            .appendingPathComponent("v2.1")
            .appendingPathComponent("english")
            .appendingPathComponent("constants_bin")
            
        logToDart("Calling ensureModels()")
        let languageRootURL = try await PocketTtsResourceDownloader.ensureModels(language: .english, directory: appSupportURL)
        logToDart("ensureModels completed")
        
        let tInitStart = Date()
        logToDart("[TTS] Initializing PocketTTS...")
        logToDart("[TTS] Loading CoreML model...")
        try await manager.initialize()
        let tInitDuration = Int(Date().timeIntervalSince(tInitStart) * 1000)
        logToDart("[TTS] PocketTTS & CoreML initialization complete (\(tInitDuration) ms)")
        
        logToDart("--- Resource Discovery ---")
        logToDart("Application Support directory passed to Manager: \(appSupportURL.path)")
        logToDart("Directory returned by ensureModels: \(languageRootURL.path)")
        logToDart("Are they identically rooted? \(languageRootURL.path.hasPrefix(appSupportURL.path) ? "YES" : "NO")")
        
        let fm = FileManager.default
        let baseModelsURL = appSupportURL.appendingPathComponent("Models").appendingPathComponent("pocket-tts").appendingPathComponent("v2.1")
        logToDart("Base model directory exists (\(baseModelsURL.path)): \(fm.fileExists(atPath: baseModelsURL.path) ? "YES" : "NO")")
        logToDart("Language directory exists (\(languageRootURL.path)): \(fm.fileExists(atPath: languageRootURL.path) ? "YES" : "NO")")
        logToDart("constants_bin exists (\(constantsBinURL.path)): \(fm.fileExists(atPath: constantsBinURL.path) ? "YES" : "NO")")
        
        if fm.fileExists(atPath: constantsBinURL.path) {
            do {
                let files = try fm.contentsOfDirectory(atPath: constantsBinURL.path)
                if files.isEmpty {
                    logToDart("constants_bin is empty.")
                } else {
                    logToDart("Files in constants_bin:")
                    for file in files {
                        logToDart("- \(file)")
                        if file.hasSuffix(".safetensors") {
                            let absPath = constantsBinURL.appendingPathComponent(file).path
                            logToDart("  -> \(absPath)")
                        }
                    }
                }
            } catch {
                logToDart("Failed to read constants_bin: \(error)")
            }
        }
        logToDart("--------------------------")
        
        logToDart("Initialization finished")
        result(["baseDirectory": appSupportURL.path, "constantsBinDirectory": constantsBinURL.path])
      } catch {
        let nsError = error as NSError
        logToDart("Error thrown: \(error.localizedDescription) (Domain: \(nsError.domain), Code: \(nsError.code))")
        result(FlutterError(code: "INIT_ERROR", message: error.localizedDescription, details: nil))
      }
    }
  }
  
  private func getAvailableVoices(result: @escaping FlutterResult) {
    Task {
        do {
            let fileManager = FileManager.default
            let appSupportURL = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            
            let constantsBinURL = appSupportURL
                .appendingPathComponent("Models")
                .appendingPathComponent("pocket-tts")
                .appendingPathComponent("v2.1")
                .appendingPathComponent("english")
                .appendingPathComponent("constants_bin")
            
            guard fileManager.fileExists(atPath: constantsBinURL.path) else {
                DispatchQueue.main.async {
                    result([])
                }
                return
            }
            
            let files = try fileManager.contentsOfDirectory(atPath: constantsBinURL.path)
            let voices = files
                .filter { $0.hasSuffix(".safetensors") }
                .map { $0.replacingOccurrences(of: ".safetensors", with: "") }
                
            DispatchQueue.main.async {
                result(voices)
            }
        } catch {
            DispatchQueue.main.async {
                result(FlutterError(code: "LOAD_ERROR", message: "Failed to list voices: \(error.localizedDescription)", details: nil))
            }
        }
    }
  }

  private func validateVoice(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let manager = self.manager else {
        result(FlutterError(code: "NOT_INITIALIZED", message: "Manager not initialized", details: nil))
        return
    }
    guard let args = call.arguments as? [String: Any],
          let voice = args["voice"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing voice argument", details: nil))
        return
    }
    
    Task {
      do {
        guard let baseDirectory = self.baseDirectory else {
            result(FlutterError(code: "NOT_INITIALIZED", message: "Base directory not set", details: nil))
            return
        }
        let languageRootURL = baseDirectory
            .appendingPathComponent("Models")
            .appendingPathComponent("pocket_tts")
            .appendingPathComponent("v2.1")
            .appendingPathComponent("english")
            
        let voiceData = try PocketTtsConstantsLoader.loadVoice(voice, from: languageRootURL)
        guard let snapshot = voiceData.cacheSnapshot else {
             result(["error": "Not a safetensors cached voice"])
             return
        }
        
        let layerCount = snapshot.layers.count
        let firstOffset = snapshot.layers.first?.offset ?? 0
        let totalFloats = snapshot.layers.reduce(0) { $0 + $1.cache.count }
        let seqLen = snapshot.cacheSeqLen
        
        let report = """
        Validation Success:
        - Voice: \(voice)
        - Layers: \(layerCount)
        - Offset: \(firstOffset)
        - Sequence Length: \(seqLen)
        - Total Floats: \(totalFloats)
        """
        result(["report": report])
      } catch {
        result(["error": error.localizedDescription])
      }
    }
  }

  private var lastVoice: String?

  private func synthesize(call: FlutterMethodCall, result: @escaping FlutterResult) {
    let t0 = Date()
    guard let manager = self.manager else {
        result(FlutterError(code: "NOT_INITIALIZED", message: "Manager not initialized", details: nil))
        return
    }
    guard let args = call.arguments as? [String: Any],
          let text = args["text"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing text argument", details: nil))
        return
    }
    let voice = args["voice"] as? String
    let t1 = Date()
    
    logToDart("[TTS] Request received: \"\(text)\" (voice: \(voice ?? "none"))")
    logToDart("[TTS] Model already loaded? YES")
    let isVoiceLoaded = (self.lastVoice != nil && self.lastVoice == voice)
    logToDart("[TTS] Voice already loaded? \(isVoiceLoaded ? "YES" : "NO")")
    if !isVoiceLoaded {
        logToDart("[TTS] Loading voice.safetensors (\(voice ?? "none"))...")
        self.lastVoice = voice
    }
    logToDart("[TTS] Beginning synthesis...")
    
    Task {
        do {
            let t2 = Date()
            let audioData = try await manager.synthesize(text: text, voice: voice)
            let t3 = Date()
            let totalMs = Int((t3.timeIntervalSince(t0)) * 1000)
            let synthMs = Int((t3.timeIntervalSince(t2)) * 1000)
            self.logToDart("[TTS] Synthesis complete. FluidAudio duration: \(synthMs) ms. Total time: \(totalMs) ms")
            
            let swiftTimings: [String: Double] = [
                "method_entered_ms": t0.timeIntervalSince1970 * 1000,
                "validation_ms": t1.timeIntervalSince1970 * 1000,
                "synthesis_begins_ms": t2.timeIntervalSince1970 * 1000,
                "synthesis_ends_ms": t3.timeIntervalSince1970 * 1000
            ]
            
            result([
                "audio": FlutterStandardTypedData(bytes: audioData),
                "timings": swiftTimings
            ])
        } catch {
            self.logToDart("[TTS] Synthesis error: \(error.localizedDescription)")
            result(FlutterError(code: "SYNTHESIS_ERROR", message: error.localizedDescription, details: nil))
        }
    }
  }

  private func deleteVoice(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let voice = args["voice"] as? String else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing voice argument", details: nil))
      return
    }
    do {
      let fileManager = FileManager.default
      let appSupportURL = try fileManager.url(
          for: .applicationSupportDirectory,
          in: .userDomainMask,
          appropriateFor: nil,
          create: true
      )
      let constantsBinURL = appSupportURL
          .appendingPathComponent("Models")
          .appendingPathComponent("pocket-tts")
          .appendingPathComponent("v2.1")
          .appendingPathComponent("english")
          .appendingPathComponent("constants_bin")
      let fileURL = constantsBinURL.appendingPathComponent("\(voice).safetensors")
      if fileManager.fileExists(atPath: fileURL.path) {
        try fileManager.removeItem(at: fileURL)
      }
      result(true)
    } catch {
      result(FlutterError(code: "DELETE_ERROR", message: error.localizedDescription, details: nil))
    }
  }

  private func getConstantsBinDirectory(result: @escaping FlutterResult) {
    do {
      let fileManager = FileManager.default
      let appSupportURL = try fileManager.url(
          for: .applicationSupportDirectory,
          in: .userDomainMask,
          appropriateFor: nil,
          create: true
      )
      let constantsBinURL = appSupportURL
          .appendingPathComponent("Models")
          .appendingPathComponent("pocket-tts")
          .appendingPathComponent("v2.1")
          .appendingPathComponent("english")
          .appendingPathComponent("constants_bin")
      try fileManager.createDirectory(at: constantsBinURL, withIntermediateDirectories: true, attributes: nil)
      result(constantsBinURL.path)
    } catch {
      result(FlutterError(code: "PATH_ERROR", message: error.localizedDescription, details: nil))
    }
  }
}

