class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "594329081e75dc42a91dd7f8185243f0151aecde9728e0dd05126e019b837782"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "804d2c1497dfaec3caf55f037699c4755ff0d9c970576aecaadfca52efe36af6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0bf2c30998348596116756bc2550c2ffc3d6a2215d580a048a450cc54a4ceca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1bf6e1a75ea4d63e1a937fce81a6713572824d277bcd8421f4a12d762590429"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40e0d637dc7811c59e7ee233e9fdeb06f2709256912b4a7715f5eadc41cb1501"
    sha256 cellar: :any,                 arm64_linux:       "169121941aa46a71a9966421b4a5bf8bf512d024935ae2e933c3fd2be83b45c2"
    sha256 cellar: :any,                 x86_64_linux:      "8a50843f3061ceac5c9d8f42fd7a1901411e00b1dff65ef0c8dab8f5fbc6287f"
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
