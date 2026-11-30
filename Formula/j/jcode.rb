class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.1.8.tar.gz"
  sha256 "a3c4b81094ea946747a6fcb3b2a6fe288182ad375d90cdad77cb333ddf817da3"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "45c2dfa3504e1c6c87d4d4804b01395d0b9f540ef0427441a1b3023da767a364"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21bc226ab6dcd42a39e4279edaf429c95221329e0f4015f85b0ad7f008bcc0ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3d2a9f1ca851e08e94d4fdf29f6d1df8c8066ba657f926d644b9bc15f11ed38"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ab0f175c0eb3b7e3a11f1254dfa3bfa0d09ea4bd08ecff5aae1dfc9f0f1a559a"
    sha256 cellar: :any,                 arm64_linux:       "274a7b750d7aff1ea15f5418b697c8d66fb184de2a6ef767927ea63f75f5cc2e"
    sha256 cellar: :any,                 x86_64_linux:      "037c18dd4e85d57785dd77b9d703eef6656227c0bb75991d90008adc13af465e"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access! :build

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Version comes from `Cargo.toml`, which is not bumped for every release tag
    ENV["JCODE_BUILD_SEMVER"] = version.to_s

    # Disable background auto-update by default
    inreplace "src/cli/args.rs",
              '#[arg(long, global = true, default_value = "true")]',
              '#[arg(long, global = true, default_value = "false")]'

    # Redirect `jcode update` to Homebrew
    inreplace "src/cli/dispatch.rs",
              "hot_exec::run_update(resolved_channel, set_channel_only)?;",
              'eprintln!("Please update jcode using: brew upgrade jcode");'

    system "cargo", "install", *std_cargo_args
    rm bin/"test_api"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jcode --version")
    assert_match "Please update jcode using: brew upgrade jcode", shell_output("#{bin}/jcode update 2>&1")

    system bin/"jcode-harness", "--cwd", testpath
    assert_match "alpha2", (testpath/"sample.txt").read
  end
end
