class CargoBinstall < Formula
  desc "Binary installation for rust projects"
  homepage "https://github.com/cargo-bins/cargo-binstall"
  url "https://github.com/cargo-bins/cargo-binstall/archive/refs/tags/v1.30.0.tar.gz"
  sha256 "91b375158e32b421e11c463dc028c24a0ec5b69e6598f86c527c2897535f23f1"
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
    manifest_sha256 "948b689184e31e4593936dddee9979475a6cc47153b96d0e90a47c54b73dfad3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3a87984214deb9dfa4971a74dfd196bbd4a3d553a65d7e2bd74cb4d83649a57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6acdbba647a5ef1a4c7dadfabd968f7836b9c833134e822890d18e037d468ce6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5cb903c2a388a3cdb215f936919271872ee8ffc42e7bdf5a18923028a60a22ab"
    sha256 cellar: :any,                 arm64_linux:       "79b24fdb90c67cf4e4f727b9a460c79599b2a6e9224350c35feadf84f9b9ca00"
    sha256 cellar: :any,                 x86_64_linux:      "10c974472ac24433728cf07aa3625bf63b87f418c2622f1d2880e92d41bdde31"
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
