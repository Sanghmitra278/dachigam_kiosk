enum IdleAction {
  none,
  exitAdmin,
  startScreensaver,
}

class IdlePolicy {
  static IdleAction evaluate({
    required int idleMs,
    required int idleSeconds,
    required bool adminOpen,
    required bool videoPlaying,
    required bool screensaverActive,
  }) {
    if (adminOpen && idleMs > 5 * 60 * 1000) {
      return IdleAction.exitAdmin;
    }

    if (!screensaverActive &&
        !adminOpen &&
        !videoPlaying &&
        idleMs > idleSeconds * 1000) {
      return IdleAction.startScreensaver;
    }

    return IdleAction.none;
  }
}