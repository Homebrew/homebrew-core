class Pixi < Formula
  desc "Package management made easy"
  homepage "https://pixi.sh"
  url "https://github.com/prefix-dev/pixi/archive/refs/tags/v0.86.0.tar.gz"
  sha256 "20bc6933bbf2cea1294ae82ba159493d91826c5c84aaf7dbcda2ce81def8ebc2"
  license "BSD-3-Clause"
  head "https://github.com/prefix-dev/pixi.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "426f31973606669bb8413515560e79c53a893901345bb9f67d4c8ed28493ff89"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2472638571d3cc31b6eee956d7cf94a2f0938fab44c821eaca93422258793fe7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5150386150eba9b3707a0d3c04666dd0178b3fda68d8e175acf62578c7ad10d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c5afd4df1054aaf8bb0806732e158375fb054253a3cb72beb681a1bb3c0ceaf"
    sha256 cellar: :any,                 arm64_linux:       "6806c07c61b24c61504e40368b6bce587bbf787993a01308432ceeacfdd38799"
    sha256 cellar: :any,                 x86_64_linux:      "d146f673118bb931f11605993be7aa9befdbaba8c7940981174eb2d89f2111af"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
    depends_on "xz" # for liblzma
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["PIXI_VERSION"] = Utils.safe_popen_read("git", "describe", "--tags").chomp.delete_prefix("v") if build.head?

    ENV["PIXI_SELF_UPDATE_DISABLED_MESSAGE"] = <<~EOS
      `self-update` has been disabled for this build.
      Run `brew upgrade pixi` instead.
    EOS
    system "cargo", "install", *std_cargo_args(path: "crates/pixi")

    generate_completions_from_executable(bin/"pixi", "completion", "-s")
  end

  test do
    ENV["PIXI_HOME"] = testpath

    assert_equal "pixi #{version}", shell_output("#{bin}/pixi --version").strip

    system bin/"pixi", "init"
    assert_path_exists testpath/"pixi.toml"
  end
end
