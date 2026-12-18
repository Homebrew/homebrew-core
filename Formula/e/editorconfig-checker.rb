class EditorconfigChecker < Formula
  desc "Tool to verify that your files are in harmony with your .editorconfig"
  homepage "https://editorconfig-checker.github.io/"
  url "https://github.com/editorconfig-checker/editorconfig-checker/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "098c80ffeeed046fc93e1cbffee1dd6a0129a0bd849dfedffbf9b6cdbddb3182"
  license "MIT"
  head "https://github.com/editorconfig-checker/editorconfig-checker.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "641e387f1369b66376837083a2276f74ff8829d3f88ef8a6ade2a7d685a14310"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82c45e2a69aee0c4fa569cc2d6207257837d988f0b63e4333f628feb0c09eaf0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82c45e2a69aee0c4fa569cc2d6207257837d988f0b63e4333f628feb0c09eaf0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82c45e2a69aee0c4fa569cc2d6207257837d988f0b63e4333f628feb0c09eaf0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4804942ee2a4250806f8919d4ae262625d0d4e708745589ee25816774c78078d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "610bbebb8f64c70fc7818aa8661bb331d1f01683f3ea8f283af16a312faa4b0b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/editorconfig-checker/main.go"
  end

  test do
    (testpath/".editorconfig").write <<~EOS
      [version.txt]
      charset = utf-8
    EOS
    (testpath/"version.txt").write <<~EOS
      version=#{version}
    EOS

    system bin/"editorconfig-checker", testpath/"version.txt"

    assert_match version.to_s, shell_output("#{bin}/editorconfig-checker --version")
  end
end
