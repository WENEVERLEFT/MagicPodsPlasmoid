pragma Singleton
import QtQml

QtObject {
    readonly property string battery_left: i18n("Left")
    readonly property string battery_right: i18n("Right")
    readonly property string battery_case: i18n("Case")
    readonly property string battery_single: i18n("Charge")

    readonly property string disconnected: i18n("Headphones disconnected")

    readonly property string socket_error_header: i18n("MagicPodsCore is not running")
    readonly property string socket_error_description: i18n("Start MagicPodsCore, then press Reconnect")
    readonly property string socket_error_button: i18n("Reconnect")

    // Tabs
    readonly property string tab_overview: i18n("Overview")
    readonly property string tab_audio: i18n("Audio")
    readonly property string tab_controls: i18n("Controls")
    readonly property string tab_devices: i18n("Devices")

    // Section headers
    readonly property string section_quick: i18n("Quick Controls")
    readonly property string section_hd_mic: i18n("HD Microphone")
    readonly property string section_sound_eq: i18n("Sound & Equalizer")
    readonly property string section_noise_control: i18n("Noise Control")
    readonly property string section_smart_audio: i18n("Smart Audio & Ear Detection")
    readonly property string section_press_hold: i18n("Press & Hold")
    readonly property string section_volume_calls: i18n("Volume & Calls")
    readonly property string section_battery_care: i18n("Battery")
    readonly property string section_headphones: i18n("Headphones")
    readonly property string section_service: i18n("Service")

    readonly property string bluetooth: i18n("Bluetooth")
    readonly property string menu: i18n("Menu")
    readonly property string menu_home: i18n("Home page")
    readonly property string menu_issue: i18n("Report issue")
    readonly property string menu_donate: i18n("Donate")
    readonly property string pin: i18n("Keep open")

    readonly property string headphones_empty: i18n("Pair headphones to make them appear in the list")
    readonly property string headphones_disconnected: i18n("Connect headphones to display their battery level and adjust settings")
    readonly property string no_controls_available: i18n("No configurable options for this device")

    readonly property string anc_off: i18n("Off")
    readonly property string anc_anc: i18n("Noise cancellation")
    readonly property string anc_wind: i18n("Wind cancellation")
    readonly property string anc_tra: i18n("Transparency")
    readonly property string anc_adaptive: i18n("Adaptive")

    readonly property string firmware: i18n("Firmware")
    readonly property string volume_reduction_off: i18n("Off")

    // HD Microphone
    readonly property string high_resolution_microphone: i18n("HD Microphone")
    readonly property string high_resolution_microphone_description: i18n(
        "Provides significantly better audio and microphone quality than Bluetooth Hands-Free mode.\n\n" +
        "When enabled, the \"MagicPods Virtual Mic\" input device is automatically created and selected.\n\n" +
        "Disable \"Conversation awareness\" while using the microphone to prevent automatic volume reduction."
    )
    readonly property string settings_mic_agc: i18n("Automatic gain control")
    readonly property string settings_mic_agc_description: i18n("Automatically adjusts voice volume by boosting quiet speech and reducing loud audio.")
    readonly property string settings_mic_a2dp_reset: i18n("Reset A2DP on mic switch")
    readonly property string settings_mic_a2dp_reset_description: i18n("Restarts Bluetooth audio after switching the microphone to fix audio playing through only one AirPod. May cause a brief pause.")
    readonly property string settings_mic_keep_alive: i18n("Keep microphone active")
    readonly property string settings_mic_keep_alive_description: i18n("Keeps the AirPods microphone stream active while HD Microphone is enabled. Recommended for Push-to-Talk in apps.")

    // Ear detection
    readonly property string ear_detection_pause_media: i18n("Pause when off-ear")
    readonly property string ear_detection_pause_media_description: i18n("Automatically pauses media playback when you remove an earbud and resumes when put back in.")
    readonly property string ear_detection_lower_volume: i18n("Lower volume when off-ear")
    readonly property string ear_detection_lower_volume_description: i18n("Temporarily lowers media volume by this percentage when one earbud is removed.")
    readonly property string ear_detection_switch_to_speaker: i18n("Switch to speaker when removed")
    readonly property string ear_detection_switch_to_speaker_description: i18n("Automatically switches Linux audio output to speakers when both earbuds are removed.")

    // Conversation awareness
    readonly property string conversation_awareness: i18n("Conversation awareness")
    readonly property string conversation_awareness_description: i18n("Automatically lowers media volume and enhances voices in front of you when you start speaking.")
    readonly property string conversation_awareness_lower_volume: i18n("Lower volume when talking")
    readonly property string conversation_awareness_lower_volume_description: i18n("How much to reduce Linux audio volume while Conversation awareness detects speech.")

    // Audio & ANC
    readonly property string personalized_volume: i18n("Personalized volume")
    readonly property string personalized_volume_description: i18n("Adjusts media volume automatically in response to your environment and listening preferences.")
    readonly property string anc_one_airpod: i18n("ANC with one AirPod")
    readonly property string anc_one_airpod_description: i18n("Allows Active Noise Cancellation to remain enabled while wearing only a single AirPod.")
    readonly property string anc_off_mode: i18n("Off Listening Mode")
    readonly property string anc_off_mode_description: i18n("Controls whether the \"Off\" noise control mode can be selected on your AirPods.")
    readonly property string anc_off_mode_do_not_change: i18n("Don't Change")
    readonly property string anc_off_mode_enabled: i18n("Enabled")
    readonly property string anc_off_mode_disabled: i18n("Disabled")

    // Digital Crown
    readonly property string digital_crown: i18n("Digital Crown")
    readonly property string digital_crown_description: i18n("Rotation direction for adjusting volume with the Digital Crown on AirPods Max.")
    readonly property string digital_crown_do_not_change: i18n("Don't Change")
    readonly property string digital_crown_back_to_front: i18n("Back to front")
    readonly property string digital_crown_front_to_back: i18n("Front to back")

    // Press and hold mode
    readonly property string press_and_hold_mode_left: i18n("Left press and hold")
    readonly property string press_and_hold_mode_right: i18n("Right press and hold")
    readonly property string press_and_hold_mode_description: i18n("Action triggered when pressing and holding the earbud stem.")
    readonly property string press_and_hold_mode_voice_assistant: i18n("Voice assistant")
    readonly property string press_and_hold_mode_noise_control: i18n("Noise control")
    readonly property string press_and_hold_mode_volume_up: i18n("Volume up")
    readonly property string press_and_hold_mode_volume_down: i18n("Volume down")

    // Press and hold ANC cycle modes
    readonly property string press_and_hold_anc: i18n("Noise control cycle")
    readonly property string press_and_hold_anc_description: i18n("Choose which listening modes pressing and holding the stem cycles between.")
    readonly property string press_and_hold_anc_hint: i18n("Select at least two modes, or clear all to leave the setting unchanged.")
    readonly property string press_and_hold_anc_do_not_change: i18n("Don't change")

    // Custom 3-band EQ
    readonly property string custom_eq: i18n("Equalizer")
    readonly property string custom_eq_description: i18n("Custom 3-band equalizer applied directly on H2-chip AirPods (Low, Mid, High).")
    readonly property string custom_eq_low: i18n("Low")
    readonly property string custom_eq_mid: i18n("Mid")
    readonly property string custom_eq_high: i18n("High")

    // Adaptive audio noise
    readonly property string adaptive_audio_noise: i18n("Adaptive mode")
    readonly property string adaptive_audio_noise_description: i18n("Adjusts how much outside noise Adaptive Audio lets through.")
    readonly property string adaptive_audio_noise_more: i18n("More noise")
    readonly property string adaptive_audio_noise_default: i18n("Default")
    readonly property string adaptive_audio_noise_less: i18n("Less noise")

    // Gestures & timings
    readonly property string press_and_hold_duration: i18n("Press and hold duration")
    readonly property string press_and_hold_duration_description: i18n("How long you need to hold the stem to trigger a press-and-hold action.")
    readonly property string press_and_hold_duration_default: i18n("Default")
    readonly property string press_and_hold_duration_shorter: i18n("Shorter")
    readonly property string press_and_hold_duration_shortest: i18n("Shortest")

    readonly property string press_speed: i18n("Press speed")
    readonly property string press_speed_description: i18n("How quickly you need to double- or triple-press the stem.")
    readonly property string press_speed_default: i18n("Default")
    readonly property string press_speed_slower: i18n("Slower")
    readonly property string press_speed_slowest: i18n("Slowest")

    readonly property string volume_swipe: i18n("Volume swipe")
    readonly property string volume_swipe_description: i18n("Allows swiping up or down on the AirPods stem to adjust volume.")
    readonly property string volume_swipe_length: i18n("Volume swipe length")
    readonly property string volume_swipe_length_description: i18n("Minimum swipe distance on the stem required to change volume.")
    readonly property string volume_swipe_length_default: i18n("Default")
    readonly property string volume_swipe_length_longer: i18n("Longer")
    readonly property string volume_swipe_length_longest: i18n("Longest")

    readonly property string end_call: i18n("End call")
    readonly property string end_call_description: i18n("Stem gesture used to end a call. The opposite gesture automatically mutes or unmutes the mic.")
    readonly property string end_call_twice: i18n("Press twice")
    readonly property string end_call_once: i18n("Press once")
    readonly property string mute_unmute: i18n("Mute and unmute")

    readonly property string bluetooth_codec: i18n("Bluetooth codec")
    readonly property string tone_volume: i18n("Tone volume")
    readonly property string tone_volume_description: i18n("Volume of AirPods sound effects such as connection chimes, low-battery alerts, and mode switches.")
    readonly property string sleep_detection: i18n("Pause when asleep")
    readonly property string sleep_detection_description: i18n("Automatically pauses media playback if your AirPods detect you have fallen asleep.")
    readonly property string optimized_charge: i18n("Optimized charge limit")
    readonly property string optimized_charge_description: i18n("Learns your daily charging routine to limit charging past 80% and reduce battery aging.")

    // Service settings
    readonly property string settings_log_level: i18n("Log level")
    readonly property string settings_log_level_description: i18n("Controls the verbosity of MagicPodsCore systemd journal logs.")
    readonly property string settings_backend: i18n("Backend")

    readonly property string ok: i18n("OK")
    readonly property string cancel: i18n("Cancel")
}
