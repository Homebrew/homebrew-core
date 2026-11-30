class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.2.4.tar.gz"
  sha256 "042f2b3d66b947353898af3888578aeca530d545f4dd8a91ced7369ced139e6b"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c49fa60decf2bcfd24fdc40e01dd2d76ad1ca5fb7c4f2d16f7db59f6a2e12e2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3329331af92e281983e6af515ebe74d84d2fdbd7993ccc474fe8c21c1943d2b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0fcb696ade87e6d9d4e4391d7b64877a9dfba6b8b5b2af1ac9f5d4e759490407"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe5c95bf6f05b9ea22637b3d5a5301d5f6a14dcec6e39f83b1ecce24855853dc"
    sha256 cellar: :any,                 arm64_linux:       "3738fae70e7da749af23a9bbc5cd0e398d98bff36fc89c0865cbb4f7a4826b2d"
    sha256 cellar: :any,                 x86_64_linux:      "aba5d58a5f1f829916ff9a5d650e181478f285f7995efa7b99df2c4806100efa"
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
