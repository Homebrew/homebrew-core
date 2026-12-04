class Fracturedjson < Formula
  desc "JSON formatter that produces highly readable but fairly compact output"
  homepage "https://github.com/j-brooke/FracturedJson"
  url "https://github.com/j-brooke/FracturedJson/archive/refs/tags/cli-v1.1.0.tar.gz"
  sha256 "0b6efec044f5c7d738f837124cdf5fc9d3b94864be8a9b07c2de8ffe22e2235a"
  license "MIT"
  revision 1

  livecheck do
    url :stable
    regex(/cli[._-]v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "736e8e4332693bca32df8c75bd31d85adf7b995eed90c6d5c92978035b57e006"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a57edd5e053e55f2d6bab72a0fc3dc4c4239953cd8380946a72a574dd6df8bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35921d7848b5894d982076ab05db4247d750c1198f0d5bce3b4d64ba84cd25db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0545a795ac385f38f7b46ac4ad48987426e807ea4181532cb80afa099dd26f7"
    sha256 cellar: :any,                 arm64_linux:       "7cae27feb3aa9021cfafad2f9eb29196b22cd23b3872e04c50d1f65ed0314999"
    sha256 cellar: :any,                 x86_64_linux:      "31b175d1d1691b9d06cfa58991efca8d8da2554524d95877c448a73b6a46e7c3"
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
