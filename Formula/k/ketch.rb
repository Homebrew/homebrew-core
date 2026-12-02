class Ketch < Formula
  desc "Web search and scraping for agents"
  homepage "https://github.com/1broseidon/ketch"
  url "https://github.com/1broseidon/ketch/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "08d46290aa03d44804d1f8793b5867f779776f68b6bc5011a7ef8a967e0b55e6"
  license "MIT"
  head "https://github.com/1broseidon/ketch.git", branch: "main"

  bottle do
    manifest_sha256 "0093004e91f31ba68f565a4c9d2a1fd318f40c80cc6528b2141fd1b8c4d0d17e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66bd337dfd4559e59b21491594f5084decef57280b9658e7367c4c2fc8136f39"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66bd337dfd4559e59b21491594f5084decef57280b9658e7367c4c2fc8136f39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "66bd337dfd4559e59b21491594f5084decef57280b9658e7367c4c2fc8136f39"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b5a7b0d1117bc8ee4bcaece99829be1527da336fbd54754879dc36a67563bb69"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "370fea22826bbedd49c0b0a8630dcd33b305adb3b75a5ab55f24c97af307a3d9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/1broseidon/ketch/cmd.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"ketch", shell_parameter_format: :cobra)
  end

  test do
    ENV["KETCH_NO_UPDATE_NOTIFIER"] = "1"
    html = <<~HTML
      <html>
        <head><title>Ketch extraction test</title></head>
      </html>
    HTML
    result = JSON.parse(pipe_output("#{bin}/ketch extract --json", html, 0))
    assert_equal "Ketch extraction test", result.fetch("title")
    assert_match version.to_s, shell_output("#{bin}/ketch --version")
  end
end
