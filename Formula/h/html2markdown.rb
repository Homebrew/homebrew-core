class Html2markdown < Formula
  desc "Convert HTML to Markdown"
  homepage "https://html-to-markdown.com"
  url "https://github.com/JohannesKaufmann/html-to-markdown/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "1b8ab6ab4ca0dbc092db0ad9b1fac0b34b5e8d1d21016a7ff05bc7bfbadde42d"
  license "MIT"
  head "https://github.com/JohannesKaufmann/html-to-markdown.git", branch: "main"

  bottle do
    manifest_sha256 "116338f2c195d52bcfc0ffc005a987ab5e44ddd850b3112d219c10381ce5e01c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6fe4edb08cb42c4da81fdf614a027c472f81b0d5b55d9094c8cc418b19ba31ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6fe4edb08cb42c4da81fdf614a027c472f81b0d5b55d9094c8cc418b19ba31ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6fe4edb08cb42c4da81fdf614a027c472f81b0d5b55d9094c8cc418b19ba31ca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e41d2c9fce4e798f2962c628f1eecbe6c0460973b8c1a941645ea704bdb19f1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2a8656f916b00a15c37c759d16a140e39eeb8e72a468b90990a128941bebe54a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cli/html2markdown"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/html2markdown --version")

    assert_match "**important**", pipe_output(bin/"html2markdown", "<strong>important</strong>", 0)
  end
end
