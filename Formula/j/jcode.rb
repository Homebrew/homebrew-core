class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.11.7.tar.gz"
  sha256 "9b9ed963c8b0a6158f25701be211c2530338ae9df38766212a61b492c844e776"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "072e8e9d94a40563d6664e61676f8a5b913b93edb41627c310bd62460de60fe3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca6a89aa6cc2b1912969bfe2e6d0242e702cfcf69858f4e4a45f95fb1301aacf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a48d6cf5b06a6f50595af28c6f969bd5cc4b6c27ce98bcf80b5490363279a6b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd30a5754a30093664e0a6b331610c4aa5667b62ef5fb1774bc6bebaabf9959d"
    sha256 cellar: :any,                 arm64_linux:       "43ab7fdf0cd498b6ff71c3219c3482904931ad65ad7ac657897e9eeaf06d7a48"
    sha256 cellar: :any,                 x86_64_linux:      "9e443e8f6b3378d270399330a60188fc8c1774e703b48bf73de48dd025b2f3ee"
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
