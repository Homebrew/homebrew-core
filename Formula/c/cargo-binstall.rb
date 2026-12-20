class CargoBinstall < Formula
  desc "Binary installation for rust projects"
  homepage "https://github.com/cargo-bins/cargo-binstall"
  url "https://github.com/cargo-bins/cargo-binstall/archive/refs/tags/v1.31.0.tar.gz"
  sha256 "cf4732637e9de31f72106d0a1a0c96254b2f22cc8caece3a9bbb6b27edd5e6ff"
  license "GPL-3.0-only"
  head "https://github.com/cargo-bins/cargo-binstall.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4ed4cdd52204e8e30faef56509a21c27b39cb806ff57f8848123d908a1fb4ad4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03a5c84e791f9cae876dcd70ef2238812345aee5d544ea04eb48da2fbd44e837"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88409b267f8ee3b52fc4744dd59d87e992a66ca7516d885679d26b89878e2300"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae494eba225fecd37e8aa85e34132ca9250c5d52b1a758ebc0a4b5748373c1bb"
    sha256 cellar: :any,                 arm64_linux:       "6d82038f161f1528ffc121d5c3c3be362a21e8e02025836bf6e9167c22488961"
    sha256 cellar: :any,                 x86_64_linux:      "88a1b496f7aaa3d3b62276e632bb7145dd20db0f865ba5d947cbbaec888f32e2"
  end

  depends_on "rust" => :build

  # `test do` block resolves a crate from crates.io
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/bin")
  end

  test do
    ENV["BINSTALL_DISABLE_TELEMETRY"] = "true"

    output = shell_output("#{bin}/cargo-binstall --dry-run radio-sx128x")
    assert_match "resolve: Resolving package: 'radio-sx128x'", output

    assert_equal version.to_s, shell_output("#{bin}/cargo-binstall -V").chomp
  end
end
