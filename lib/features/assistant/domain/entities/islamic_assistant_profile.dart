import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:aideen/features/voice/domain/entities/voice_playback_settings.dart';

part 'islamic_assistant_profile.freezed.dart';
part 'islamic_assistant_profile.g.dart';

@freezed
class IslamicAssistantProfile with _$IslamicAssistantProfile {
  const factory IslamicAssistantProfile({
    required String id,
    required String displayName,          
    String? customSystemPrompt,  
    required String defaultMadhhab,       
    required String perspectiveMode,      
    required String citationStyle,        
    required String confidenceMode,       
    required String responseStyle,        
    required String languagePreference,   
    required bool ttsEnabled,             
    String? voiceId,             
    VoicePlaybackSettings? voiceSettings,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _IslamicAssistantProfile;

  factory IslamicAssistantProfile.fromJson(Map<String, dynamic> json) => _$IslamicAssistantProfileFromJson(json);
}
