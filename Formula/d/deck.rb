class Deck < Formula
  desc "Creates slide deck using Markdown and Google Slides"
  homepage "https://github.com/k1LoW/deck"
  url "https://github.com/k1LoW/deck/archive/refs/tags/v1.24.9.tar.gz"
  sha256 "d27ec8f41da2050670846e2fb8795010c3d1274ac578060cb47c2367e9dc85b2"
  license "MIT"
  head "https://github.com/k1LoW/deck.git", branch: "main"

  bottle do
    manifest_sha256 "1722d4d6a298c25904b35284d3efe4673d4cf6924c720bfd9d5a0aecda640a10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6535bb0f64e487782414c019a8ebc4cbfb133de61c004ffe67f24359a14f5938"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6535bb0f64e487782414c019a8ebc4cbfb133de61c004ffe67f24359a14f5938"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6535bb0f64e487782414c019a8ebc4cbfb133de61c004ffe67f24359a14f5938"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a5d89533b0c184d9f006c61fc2238000f3171a71d5fdebad24aaab9f45a39df"
    sha256 cellar: :any,                 x86_64_linux:      "971bbb93f92600e46cabdc62e59e8708e21db0bd9bec016a7dd9dbef522d99c9"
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
