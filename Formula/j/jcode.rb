class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "909a76ba068a4f19795e9b509efa3eff0d61a0b8d37b50192a5b0f616179a8ba"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "61b5f31273d3fda53e5e67baf82f75cb70f7c3218f61810d30a776e97c9ca991"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27ed416568aa078c1f3e653fd7dca2077fd0ef726c7494fd709b2afa943cf396"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50935e37e787cc1cb14a77206db8c086b6b29de9d8088b55f9c5d0b7796ae1ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1865e548e0119a7ef98e875a9d20006290896b1ef94ded9db7f476854c23847f"
    sha256 cellar: :any,                 arm64_linux:       "b7082a04968d0e48483a23078865b3e101eaba7eae924b4e15564fb1b22de5c5"
    sha256 cellar: :any,                 x86_64_linux:      "d83fd8ff858a9530637c471ab90ca13d38ded4f65079bb8bdde4e500261c1664"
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
