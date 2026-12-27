class Fracturedjson < Formula
  desc "JSON formatter that produces highly readable but fairly compact output"
  homepage "https://github.com/j-brooke/FracturedJson"
  url "https://github.com/j-brooke/FracturedJson/archive/refs/tags/cli-v1.1.1.tar.gz"
  sha256 "ac5da2b2b55aa40f4911587c5d855e91eba7189d2351482de411eef03ab524da"
  license "MIT"

  livecheck do
    url :stable
    regex(/cli[._-]v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "4b04e256dffa050fe4fcf39bfb972a5bb0da99fb35022e205057ef51e34d8e87"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c27a29fedce78e70dedfdbc98f65eb64a1a41e86d66a47e634b64a47e0921f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fda6f15fc3f3ccde06596e1498f0005306e7f94c44a939932828cbb319dab0a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57c5a7422711d0c9c5952c2b353dc331ad520590e2264b86b016069340472fde"
    sha256 cellar: :any,                 arm64_linux:       "0c5f9ec9095e4e1a755cbaec804e2aa87bb2423fb8214bb40924fe049aed8132"
    sha256 cellar: :any,                 x86_64_linux:      "941823540448856f4ae8c2ea21e710736d714c447f481f2a54df9dfe90bff7bb"
  end

  depends_on "dotnet@10"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    system "dotnet", "restore", "Cli/Cli.csproj", "--use-current-runtime"
  end

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = dep("dotnet").to_formula
    args = %W[
      --configuration Release
      --no-self-contained
      --output #{libexec}
      --use-current-runtime
    ]
    system "dotnet", "publish", "Cli/Cli.csproj", *args
    (bin/"fracjson").write_env_script libexec/"fracjson", DOTNET_ROOT: dotnet.opt_libexec
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fracjson --version")

    input_json = <<~JSON
      {"BasicObject":{"ModuleId":"armor","Locations":[[11,2],[11,3],[11,4],[11,5],[11,6],[11,7],[11,8],[11,9],[11,10],[11,11],[11,12],[11,13],
      [11,14],[1,14],[1,13],[1,12],[1,11],[1,10],[1,9],[1,8],[1,7],[1,6],[1,5],[1,4],[1,3],[1,2],[4,2],[5,2],[6,2],[7,2]],"Seed":272691529},
      "SimilarArrays":{"Katherine":["blue","lightblue","black"],"Logan":["yellow","blue","black","red"],"Erik":["red","purple"]}}
    JSON
    output = pipe_output("#{bin}/fracjson", input_json, 0).chomp
    assert_operator output.lines.count, :>, 3
  end
end
