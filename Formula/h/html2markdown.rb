class Html2markdown < Formula
  desc "Convert HTML to Markdown"
  homepage "https://html-to-markdown.com"
  url "https://github.com/JohannesKaufmann/html-to-markdown/archive/refs/tags/v2.5.3.tar.gz"
  sha256 "25ba7389886b85605a948faab8f982070e667f8974903973bda50c19c71dbb09"
  license "MIT"
  head "https://github.com/JohannesKaufmann/html-to-markdown.git", branch: "main"

  bottle do
    manifest_sha256 "9e805ed32988fb8c20917d56b4f80ecc4c3129ecfbebd98e75dadc26014dc215"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "304e0124166cb0898ee4d9c4b1e4ad16baae76896eac573dfe6c70af70ffbb4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "304e0124166cb0898ee4d9c4b1e4ad16baae76896eac573dfe6c70af70ffbb4a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "304e0124166cb0898ee4d9c4b1e4ad16baae76896eac573dfe6c70af70ffbb4a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "17523b638b1231ef3467f6f6b08e6ab7e9988049a24f63423e0505de48338cec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "00bba8150502895335ab6c58551de3ce81994de0121c42030099827564152a52"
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
