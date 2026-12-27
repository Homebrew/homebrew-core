class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "dc0bf6e417a7d56518c1f4a35ce57450a58ae928986e7631d7de83e4321bc805"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6a6fe2531af5ab0868405e68a06f5efabc2a7268f6885e10a36eae7562a7b2ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0686624a3c03fd63fe9b4118999f81abb99e22d1a6d302d78ffa9123bd565ed6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a2d50f87d560d8d01280cbd4fbd45cdacd8c162734d0fb36cdb32d2606d7602"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ffe102cec0bda48495f51ff1a067d5aa97b3251f6f3bb5a1332a225ad7f0768"
    sha256 cellar: :any,                 arm64_linux:       "d099e79099f68be98f2408744fc5e4f66b9b7997dadad47e8f645557053eb916"
    sha256 cellar: :any,                 x86_64_linux:      "c73c5b7bb27b1ad5f8dfbeb7c43638a837504713369829efdc5b7706133ecfcb"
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
