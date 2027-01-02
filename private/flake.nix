{
  description = "Stand-in used without access to the private settings";

  outputs = _: {
    darwinModules = {
      default = { };
      work = { };
    };
  };
}
