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
    manifest_sha256 "ef4bf0b6f16023ccb28ef6c58d28a577e84f8e1aaef74123728174ceda25f9ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f4f09dbd0d82b587a3337bd1e2942e2b62467d26d3a95d335f6f25bc24e1f83"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "542e144b5a91064b4eae8a1041d2cc1f232966d3ec2da157c6d3d530e07ed4db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97b886e25363fd5c17e8e13eb1001bcd5798599c649a2e7ccf2f0b2e4ebc5686"
    sha256 cellar: :any,                 arm64_linux:       "70e867569f166b5343211ab9694e972ebcf4ddbd67b763db9ccebd56cc83748b"
    sha256 cellar: :any,                 x86_64_linux:      "0ca6418bb396feb6314d82b3b8b50ff40fabf9fdef3d7cb936aff94b96c43304"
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
