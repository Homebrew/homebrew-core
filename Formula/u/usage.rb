class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v8.0.0.tar.gz"
  sha256 "6d1ff8b1b75ae522388d2db31a6cb0e108cdc798a7fb6b3c854d20b82f4ebb9b"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "898d68ed2fe1e7e3d3a7c035ade3b6c9009bf65d473b36c5c9423b4bfa8e1ffb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41e3305917c6e199bd9197abb5eda7f83065abad61f6be57118e4ef7d050ed71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a24d10cf992a27cc1548c4683ccc4fd944db263b5e53cc28ba31af72a83aec24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dae3d0d8f7cd25a1a8fb9a314cac24d5ccba16b5c5be47c2487a2cf046479a43"
    sha256 cellar: :any,                 arm64_linux:       "ae3fcc0f73efeecb9ac60b6ee831894afee57a4d2094d7260628a25481577042"
    sha256 cellar: :any,                 x86_64_linux:      "7d15031a88d13cbfd740ab7645ca80ebeefdb06211f36e3817b44e31e69ff5b3"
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
