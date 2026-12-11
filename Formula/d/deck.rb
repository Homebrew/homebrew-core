class Deck < Formula
  desc "Creates slide deck using Markdown and Google Slides"
  homepage "https://github.com/k1LoW/deck"
  url "https://github.com/k1LoW/deck/archive/refs/tags/v1.24.7.tar.gz"
  sha256 "7089daea8033189f99d3e57ad3ad6229eaa4190706f7538d961a70e698fc499c"
  license "MIT"
  head "https://github.com/k1LoW/deck.git", branch: "main"

  bottle do
    manifest_sha256 "cdb9821afbe2bd2ad7053d41f95540470e43ab4e0aa4b4ffb54b2cc315fe2f28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5dfac0cc10e78cd5b76dd641137af996c6e8b85b7ae92cb556116294f4af5fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5dfac0cc10e78cd5b76dd641137af996c6e8b85b7ae92cb556116294f4af5fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5dfac0cc10e78cd5b76dd641137af996c6e8b85b7ae92cb556116294f4af5fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d74fe9a8ff396045357b88ee1cf0ef545d1e8c5eb906bdaf134014cf58a5af6d"
    sha256 cellar: :any,                 x86_64_linux:      "4f1ccceacec3c3ceeb258fe49a335e644b07d22bbfbbcdba2fbc87af96dfb3a7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/deck"

    generate_completions_from_executable(bin/"deck", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deck --version")
    assert_match "presentation ID is required", shell_output("#{bin}/deck export 2>&1", 1)
  end
end
