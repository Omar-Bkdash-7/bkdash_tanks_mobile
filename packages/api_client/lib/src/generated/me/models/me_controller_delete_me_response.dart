import 'me_controller_delete_me_response_ok.dart';

class MeControllerDeleteMeResponse {
  const MeControllerDeleteMeResponse({required this.ok});

  factory MeControllerDeleteMeResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return MeControllerDeleteMeResponse(ok: MeControllerDeleteMeResponseOk.fromJson(json["ok"]));
  }

  final MeControllerDeleteMeResponseOk ok;

  static const _knownKeys = <String>{"ok"};

  Map<String, Object?> toJson() => {"ok": this.ok.toJson()};
}
