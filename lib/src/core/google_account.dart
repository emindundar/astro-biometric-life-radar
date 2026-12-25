import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'cloud.dart';
import 'sync.dart';

class GoogleAccount implements Account {
  static const isSetUp = bool.fromEnvironment('GOOGLE');

  GoogleAccount([Future<void> Function()? start])
    : _start = start ?? GoogleSignIn.instance.initialize;

  final Future<void> Function() _start;
  Future<void>? _ready;

  Future<GoogleSignInAuthorizationClient> _client() async {
    try {
      await (_ready ??= _start());
    } on Object {
      _ready = null;
      rethrow;
    }
    return GoogleSignIn.instance.authorizationClient;
  }

  @override
  Future<Cloud?> connect() async {
    await leave();
    try {
      await (await _client()).authorizeScopes([DriveCloud.scope]);
      return _drive();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw CloudAway();
    } on PlatformException {
      throw CloudAway();
    }
  }

  @override
  Future<Cloud?> resume() async => _drive();

  @override
  Future<void> leave() async {
    try {
      await _client();
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      return;
    } on PlatformException {
      return;
    }
  }

  DriveCloud _drive() {
    String? last;
    return DriveCloud(http.Client(), ({bool renew = false}) async {
      try {
        final client = await _client();
        if (renew && last != null) {
          await client.clearAuthorizationToken(accessToken: last!);
        }
        final found = await client.authorizationForScopes([DriveCloud.scope]);
        if (found == null) throw CloudDenied();
        last = found.accessToken;
        return {'authorization': 'Bearer ${found.accessToken}'};
      } on GoogleSignInException {
        throw CloudAway();
      } on PlatformException {
        throw CloudAway();
      }
    });
  }
}
