class Deck < Formula
  desc "Creates slide deck using Markdown and Google Slides"
  homepage "https://github.com/k1LoW/deck"
  url "https://github.com/k1LoW/deck/archive/refs/tags/v1.24.8.tar.gz"
  sha256 "a27d6bcdbc8ae2e56fc840583103c01d76a445e56c6949f142d591f74b55383c"
  license "MIT"
  head "https://github.com/k1LoW/deck.git", branch: "main"

  bottle do
    manifest_sha256 "8c68b3083a22b29b283cc9029f6f24018c81546aac22cf0bece031b86cebb3ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d682df87a38f2ac5a338d8c3b20198a965e712ab09a76222bc796de7908dc4bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d682df87a38f2ac5a338d8c3b20198a965e712ab09a76222bc796de7908dc4bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d682df87a38f2ac5a338d8c3b20198a965e712ab09a76222bc796de7908dc4bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0738a436ee5f4819df77f37d45c1f9e121d009ffc640dc109d33186e812d388"
    sha256 cellar: :any,                 x86_64_linux:      "bef40b13c627d380fe0d41f89b51a12954a65a3f05a41bed1098500098aa6851"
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
