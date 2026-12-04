class Deck < Formula
  desc "Creates slide deck using Markdown and Google Slides"
  homepage "https://github.com/k1LoW/deck"
  url "https://github.com/k1LoW/deck/archive/refs/tags/v1.24.6.tar.gz"
  sha256 "660b7d03c690dd2763b9908d86556e982f2ddba6e744b4edb2ea7a4fda072941"
  license "MIT"
  head "https://github.com/k1LoW/deck.git", branch: "main"

  bottle do
    manifest_sha256 "76c2b904c0ece0e868a8cd033042453fe1799ba0f4236fdfc70e8c5293cc3730"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef3257bf9478e2a3cebdc8ea270ed800ee973de8ae8378ec9fa993caf0cf82e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef3257bf9478e2a3cebdc8ea270ed800ee973de8ae8378ec9fa993caf0cf82e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef3257bf9478e2a3cebdc8ea270ed800ee973de8ae8378ec9fa993caf0cf82e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d8bfa143c808c613f594b474b56742d266e3bc72d65e327b477e81908b806b57"
    sha256 cellar: :any,                 x86_64_linux:      "52a166be3629ce37ee7e9a05bf8e1a988684e6f83f2d5f615ed0ab92f488d111"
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
