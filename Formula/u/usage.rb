class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v8.0.0.tar.gz"
  sha256 "6d1ff8b1b75ae522388d2db31a6cb0e108cdc798a7fb6b3c854d20b82f4ebb9b"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "20bde922eecba5c74b06a903afe00b8a5d36030533b58f81bee9b53ba65991a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c334789986e8eab9f7da0774a95fefeb146977d8440a60f89e03a1276d4d318"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad7cb753d2c0df56673b523e8f058275caf41d3c0e3991f49b04fb2b1260bed0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b7f48708fc4b9f80e3288bd3b09fc3456ccdba2aeeb288688cd70f16edde7ef1"
    sha256 cellar: :any,                 arm64_linux:       "b6a0ac18bbc5e318af6d03e2f69d5b4e0d5105b9737c54520b0fe6e9597f9798"
    sha256 cellar: :any,                 x86_64_linux:      "43d8f50ef86c05940ba0a5e7c5d8368cba66c165812cc703a872d052c6339b21"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
    man1.install "cli/assets/usage.1"
    generate_completions_from_executable(bin/"usage", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/usage --version").chomp
    assert_equal "--foo", shell_output("#{bin}/usage complete-word --spec 'flag \"--foo\"' -- --f").chomp
  end
end
