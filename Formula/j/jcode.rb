class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "ac718e8a619c3ca2c7ec6a063f9b2f3f3ccf1f9de1dfb070be335c51f556ccbe"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5f7d3476b4d8f446116139dc2ea9b8229bcb958e34a528c96f14e3140b7b086e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf0a21a63c290dd8c3a983e10a8021ddf632e3ed5d15556d824dcfc8e1f0aca2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a4a509de7d9953dd20b8650dff1f85b07da4139d4c38f388aa4729a5812cd98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dade2c112911d5d2c33973b8f49c9fc65d464cae05f989a17ed6ec91e0644e62"
    sha256 cellar: :any,                 arm64_linux:       "8d480bbea2f9bad4862cb233bcfdecb6beac892462834e40c122738bed4bf636"
    sha256 cellar: :any,                 x86_64_linux:      "d58ce8ce229e877a241417f065de5ff4dd291078b436e698024c8c931faf81b9"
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
