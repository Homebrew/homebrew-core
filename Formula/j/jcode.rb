class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "9789b0e0bfb84714b17030abf037b7b3bc784573a7aebf1961e0579a7d27c292"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a528c04708fd8271f0d65484061a4b556d92557b92e382975f76572165c83c09"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0f69acc848c451c8d54e6333598dc79dd6d6941f8384a3d4cd038a9db1ef64f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "341b5ca5fb94dcd1c838b0dc554a8ce4c80bf941511ced4aced10e0a43976e81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "691cc6cfe4228cb12234e7087fc62402e68ebda2db6de94b306453809b66b715"
    sha256 cellar: :any,                 arm64_linux:       "5d5d5a6f5b244f9de812cc2df7f2a7a4392f355ecd1317bfa8f85c02aa03f286"
    sha256 cellar: :any,                 x86_64_linux:      "db7d826c6833b0a45a619e3d2512354a19d90759ea0f863a93d00f31c56f92ee"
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
