class Jcode < Formula
  desc "AI coding agent harness for the terminal"
  homepage "https://jcode.sh"
  url "https://github.com/1jehuang/jcode/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "ef739f0a5db53f3294b7ae5cb5830bd588b515540237d0347203a47fa4fdd6de"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d23cf861d2b8db3ff61089b5449b7ab1a41e30dcd978f90bc2ed3aee0913e8cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "85242927e107e590889fae71ac3cba0aa1500a0e84be038041404d7c0b188301"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42c508d075c5312ecfb5acb87acbac074333ce2603414776410355e0ac3d7dc4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00ddab6880513196f1cbc3ff149a70d937bf418437d8b19471e56d3637d0c142"
    sha256 cellar: :any,                 arm64_linux:       "2cf7b92505559f8cd6fd3680e96eeefb87c89b890e71c2c1692e46941ca368d2"
    sha256 cellar: :any,                 x86_64_linux:      "cd230abb444d27176eb8bc0472765c2722603f62065a2044efedd05d20a39265"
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
