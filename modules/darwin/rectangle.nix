let
  shift = 131072;
  ctrl = 262144;
  opt = 524288;
  cmd = 1048576;

  bind = modifierFlags: keyCode: { inherit keyCode modifierFlags; };
  cmdOpt = bind (cmd + opt);
  ctrlOpt = bind (ctrl + opt);
  ctrlOptShift = bind (ctrl + opt + shift);
  ctrlOptCmd = bind (ctrl + opt + cmd);
in
{
  # Key codes are physical positions, so letters differ under Dvorak.
  system.defaults.CustomUserPreferences."com.knollsoft.Rectangle" = {
    launchOnLogin = true;
    hideMenubarIcon = true;
    subsequentExecutionMode = 0;

    leftHalf = cmdOpt 123;
    rightHalf = cmdOpt 124;
    topHalf = cmdOpt 126;
    bottomHalf = cmdOpt 125;
    topRight = cmdOpt 34;
    bottomLeft = cmdOpt 38;
    bottomRight = cmdOpt 40;

    firstThird = ctrlOpt 2;
    centerThird = ctrlOpt 3;
    lastThird = ctrlOpt 5;
    firstTwoThirds = ctrlOpt 14;
    lastTwoThirds = ctrlOpt 17;

    maximize = cmdOpt 3;
    maximizeHeight = ctrlOptShift 126;
    center = ctrlOpt 8;
    restore = cmdOpt 51;
    larger = cmdOpt 24;
    smaller = cmdOpt 27;

    nextDisplay = ctrlOptCmd 124;
    previousDisplay = ctrlOptCmd 123;

    toggleTodo = ctrlOpt 11;
    reflowTodo = ctrlOpt 45;
  };
}
