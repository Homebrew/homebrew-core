class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "87c0ed467c53e3d2a63f69e3444bdc0bf6dbdc9ec1a1052618068241f1d4a3c8"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3c891910ec01f4fba48eb59f1471864a3c6f30594a0ffeb0bd22e42bad942171"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ccd7032df8dbae30d89ce3184ac85cef9fd8a10c6cf1c52dcbba8c8323a21d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a68a2c4ca07b6c954423afe2d28fd85ba31d78f80b875284dff5f792ed55f857"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "415965fd629e15e527708e8e461a02d11a97b10f35d1ba0458283c89eeae9ffc"
    sha256 cellar: :any,                 arm64_linux:       "49b5f8d21ef9a697b0439e6799e5df330cd9290feb36f919c6a14b937e0cddbb"
    sha256 cellar: :any,                 x86_64_linux:      "09a62bdf221b297c926093cfbca8bbcf18c884a8535153ff899985b0e5e831e1"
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
