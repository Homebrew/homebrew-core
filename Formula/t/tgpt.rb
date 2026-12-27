class Tgpt < Formula
  desc "AI Chatbots in terminal without needing API keys"
  homepage "https://github.com/aandrew-me/tgpt"
  url "https://github.com/aandrew-me/tgpt/archive/refs/tags/v2.17.0.tar.gz"
  sha256 "babeb74ba164ed9014fddf8503588b3f9750d53990b9f6253dc17a3789e21f7b"
  license "GPL-3.0-only"
  head "https://github.com/aandrew-me/tgpt.git", branch: "main"

  bottle do
    manifest_sha256 "116cace7d75fb6c9f41e67ab045ff2d2c8f34dbc85937a6371217bb6c5495ee2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6fec475ae18a4b539e32d0903210492a86a2b964d61748f91f84a8987814cd0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "692e05864bef1d5dee33c400373351805143b2030a41415580d37a90156a054d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "552deec53bc5bdab295488d3459c5fbefc164e7eb0862c2821046b3cbb3d84b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7773c5c41c071e39c3677a201d9c69a2cc6329b5742996d1f2effe2d04f8c50b"
    sha256 cellar: :any,                 x86_64_linux:      "bc0a66f8c16f3d224035c9b0e6beef9cff34072831ee58a3b82a882025139054"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "libx11"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tgpt --version")

    # The free default providers keep changing their access rules, so query a local port with nothing listening
    url = "http://127.0.0.1:#{free_port}/v1/chat/completions"
    output = shell_output("#{bin}/tgpt --quiet --provider ollama --url #{url} 'What is 1+1' 2>&1", 1)
    assert_match "connect: connection refused", output
  end
end
