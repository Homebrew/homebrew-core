class Gollama < Formula
  desc "Go manage your Ollama models"
  homepage "https://smcleod.net"
  url "https://github.com/sammcj/gollama/archive/refs/tags/v2.0.8.tar.gz"
  sha256 "6230b029e60960c66463b2c8afdfaf4a8ec06d94d71cfb782f9230d2dff27d1f"
  license "MIT"
  head "https://github.com/sammcj/gollama.git", branch: "main"

  bottle do
    manifest_sha256 "fc7a32e50d26a42beb1015ddeb810aa6ea0136f4df8d1ff207a16496c770ff54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7b92f66494a4dcc3d28570a3c22ea1573a312b9294ecf34744729ce08ee58ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8f6c1f94c8a54c1dd16b30aa8d0f08dadc6a698564c520d1131a524a62aaa57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf5aa6df9eb805bc4fb462d16d16556f7c975bd23746badbe4c358037b13cb8d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bff7a8b4ab0107bad50f62f3a3ba48c1687eb6eb6c7478962dd91d6b2d51d84e"
    sha256 cellar: :any,                 x86_64_linux:      "974d80bcfe7784dcf6ff9bf727facb30fb8392e35bca75c6ffed0c3c538c16ed"
  end

  deprecate! date: "2026-12-14", because: :repo_archived
  disable! date: "2027-12-14", because: :repo_archived

  depends_on "go" => :build
  depends_on "ollama" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gollama -v")

    port = free_port
    ENV["OLLAMA_HOST"] = "localhost:#{port}"

    with_test_process(formula_opt_bin("ollama")/"ollama", "serve") do
      sleep 3
      output = shell_output("#{bin}/gollama -h http://localhost:#{port} -s chatgpt")
      assert_match "No matching models found.", output
    end
  end
end
