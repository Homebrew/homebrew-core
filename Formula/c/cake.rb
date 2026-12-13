class Cake < Formula
  desc "Cross platform build automation system with a C# DSL"
  homepage "https://cakebuild.net/"
  url "https://github.com/cake-build/cake/archive/refs/tags/v7.1.0.tar.gz"
  sha256 "24159455c6377911bdb5d1749dd24aa43ab35b614f8c394215dfbcfd027a5aea"
  license "MIT"

  bottle do
    manifest_sha256 "5d2db5ff3d08b9782b913b16e55e7d41af28a856e46cb42bd037b2406554a594"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12341b10d2504fdfe7d38de4cddebe82e4767f7a2168cbe9cc201b13bf73d4fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "277084d2a57133203e5cd8dbb635a1b3b383743536dc9e2d7468e2364a0beaa6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23c77073c7ceb099e36b313d64eb7f13e33cdd3b4f97463e4cf12c17119199ca"
    sha256 cellar: :any,                 arm64_linux:       "6460c5ab267c8c61f98792ad164e3e2d6d59fb8833d31523dcbf065ffb21647a"
    sha256 cellar: :any,                 x86_64_linux:      "2477f945124d0a4922cabaa147953704a7378d6bcb1d27b37dfb235f29e6302d"
  end

  depends_on "dotnet"

  conflicts_with "coffeescript", because: "both install `cake` binaries"

  deny_network_access!

  def dotnet = dep("dotnet").to_formula

  def fetch
    ENV["XDG_RUNTIME_DIR"] = buildpath
    system "dotnet", "restore", "src/Cake", "--use-current-runtime",
           "-p:TargetFrameworks=net#{dotnet.version.major_minor}"
  end

  def install
    ENV["XDG_RUNTIME_DIR"] = buildpath
    # Ignore dotnet version specification and use homebrew one
    rm "global.json"

    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-self-contained
      --use-current-runtime
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
      -p:TargetFrameworks=net#{dotnet.version.major_minor}
      -p:Version=#{version}
      -p:WarningsNotAsErrors=NU1902%3BNU1903
    ]

    system "dotnet", "publish", "src/Cake", *args
    bin.install_symlink libexec/"Cake" => "cake"
  end

  test do
    (testpath/"build.cake").write <<~EOS
      var target = Argument ("target", "info");

      Task("info").Does(() =>
      {
        Information ("Hello Homebrew");
      });

      RunTarget ("info");
    EOS
    assert_match "Hello Homebrew", shell_output("#{bin}/cake build.cake")
  end
end
