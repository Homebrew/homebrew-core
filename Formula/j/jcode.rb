class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "9c676c9e644508379b76df7e42f720cb7e5874103956dccf80b18bc1b88b60d6"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "261c48be1273073c8c0cc730ef637be12165691c2388905bbdaa81248182c28d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba06ced5375ca7ebe4e44661a5f3f0af2bfc8bdd80424cf87c51566461c43b58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2fb1058f7b7de6f492c1c312e88f7a74f3d7eab2041a2f4c3d8c021025d4d6c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81669fa60e9d19ce4e24747fd8705e548620deea9589a2cf6f1baef3b52634e7"
    sha256 cellar: :any,                 arm64_linux:       "646324a365bf84eced4fb0c3b6915d33d2f462ce4f9609d6c9737ad1da2efcd8"
    sha256 cellar: :any,                 x86_64_linux:      "001cadbce2b8a9a6835fd6d2c55ed136866c719e3c96a4e2527cce7718efee3e"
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
