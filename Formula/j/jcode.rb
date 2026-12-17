class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "466c50431717862ef11051e9c32ad74df9a59067d3ea45aba530a98607e8027f"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b03235afbdfcc94baa33e23b3ebc13f3eb59bd60c596561f7b6e4f9070cd3c41"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff4f0c9739b1644a77259123f013ba75e4c6fdc177a2afcf241250b801147bc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9b473724acb1616b41bd9e3b51f52c1a687df5f97191eff8c7c650813db995a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "76201cecb5513d1b3bea1d4f1ddbc969e8cd7438ad99a1c8e5f99a17193f6e95"
    sha256 cellar: :any,                 arm64_linux:       "a9ecceb4d039b146f18cd243100bf7652f414aa31212138ff47a67cc67b827cd"
    sha256 cellar: :any,                 x86_64_linux:      "2526ef9e93ca9771eb8fa4ee25d4fcc2b4439d180b8c6bae283ab5b70c45b2b0"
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
