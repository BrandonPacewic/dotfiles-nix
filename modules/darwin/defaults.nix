let
  dvorak = {
    InputSourceKind = "Keyboard Layout";
    "KeyboardLayout ID" = 16300;
    "KeyboardLayout Name" = "Dvorak";
  };
  inputMethod = bundle: {
    "Bundle ID" = bundle;
    InputSourceKind = "Non Keyboard Input Method";
  };
  characterPalette = inputMethod "com.apple.CharacterPaletteIM";
  pressAndHold = inputMethod "com.apple.PressAndHold";
in
{
  system.defaults = {
    finder = {
      _FXShowPosixPathInTitle = true;
      AppleShowAllFiles = true;
      FXDefaultSearchScope = "SCcf";
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv";
      FXRemoveOldTrashItems = true;
      ShowExternalHardDrivesOnDesktop = true;
      ShowMountedServersOnDesktop = true;
      ShowPathbar = true;
      ShowRemovableMediaOnDesktop = true;
      ShowStatusBar = true;
    };

    dock = {
      autohide = true;
      launchanim = false;
      mineffect = "scale";
      mru-spaces = false;
      show-recents = false;
    };

    NSGlobalDomain = {
      AppleEnableSwipeNavigateWithScrolls = false;
      AppleIconAppearanceTheme = "RegularDark";
      AppleICUForce24HourTime = true;
      AppleInterfaceStyle = "Dark";
      AppleKeyboardUIMode = 2;
      ApplePressAndHoldEnabled = false;
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticInlinePredictionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
    };

    # Three fingers navigate pages; four switch Spaces and open Mission Control.
    trackpad = {
      TrackpadThreeFingerHorizSwipeGesture = 1;
      TrackpadThreeFingerVertSwipeGesture = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
    };

    CustomUserPreferences."com.apple.HIToolbox" = {
      AppleCurrentKeyboardLayoutInputSourceID = "com.apple.keylayout.Dvorak";
      AppleEnabledInputSources = [ characterPalette dvorak pressAndHold ];
      AppleSelectedInputSources = [ pressAndHold dvorak ];
    };
  };
}
