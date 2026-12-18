class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v7.6.1.tar.gz"
  sha256 "67081e6757ebad50307a79f6f99680f9a3c882c034764599295459b1f84427c5"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "0baa9f0b05f044eededc4a9971bf757ca83ea5e43457149cc3b63d9a8d71d1c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb2f537c82ab566f9c4ce2bc7d2e58cf50f61c927855dcf05c884ceb66394a98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5da8c381e6591793a793da1d32bb3fc20824f8c947147bbd5da88bf19cc1dd52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2d021f2d432e84101168ad6ca811cee9471ce65fcfa88b06f9edb5003af003e"
    sha256 cellar: :any,                 arm64_linux:       "ef975bbb87cd2d8d04f0b0470dd0bfd94e0535eb40289b59840e01eba3460416"
    sha256 cellar: :any,                 x86_64_linux:      "e3f168727406ad21d450ff6d6acf88b85526bde169f907162f32a33c5f4c4f47"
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
