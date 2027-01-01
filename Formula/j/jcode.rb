class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "c7026b282634f5995d4c5118f33026ce46d44e19ef77e8e558ea5b694d6d91e4"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f78ba8c2396c870832981e76e979490c73f1178f5413e51389b8be99686b14d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfe164c77c2a3fa6cd321ab5ec8ca42f85bd1924d3f8bf796631eb547e46b056"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd221e471da36cfbc1188284462e98c41ae9102225f1e2f8f9c75fd382e453df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e0ff8fcd0234f576bfa5d6bb87a68ef3c1a345a6a3e245d904431aa33d72c50"
    sha256 cellar: :any,                 arm64_linux:       "ee7e18f4ab011826bfd43cfb4cc99f67f32a55519d1ca20794447c98a0d7b3cf"
    sha256 cellar: :any,                 x86_64_linux:      "f1cc4c7174faa6a7cd64b6aa1916eeb9784d22814611105229d3147f1b7b8ad1"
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
