class Harper < Formula
  desc "Grammar Checker for Developers"
  homepage "https://writewithharper.com"
  url "https://github.com/Automattic/harper/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "8c6c39bbc291c22eb4f905985d840f0d603cf8c6c1b21c9f9757a7e9e95310a9"
  license "Apache-2.0"
  head "https://github.com/Automattic/harper.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ef5879bc546045dc2bbf557bdac55d1c3d2edd983221832787faa4febc823eab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb6a0f0e95926f08902c689492234a1089410936723deb16c4d2db04c79d2744"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f59c632f5c49b71a504dd516dc2487326adf2e2a12551e0bee6e418dad7c7e89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50c44421e138f070c6b43cff5438d9c0fb1948d4a0a9af29d5e2d07ce9bcdaef"
    sha256 cellar: :any,                 arm64_linux:       "ee24fb2b9d0821cce708aa4b3ebd66eac945bf6bcd79050e93b7361910bb1158"
    sha256 cellar: :any,                 x86_64_linux:      "7320ed557657094700bb755ed3c75c260c1f5f53e91d8b869bfde4cb0767a8e2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "harper-cli")
    system "cargo", "install", *std_cargo_args(path: "harper-ls")
  end

  test do
    # test harper-cli
    (testpath/"test.md").write <<~MARKDOWN
      # Hello Harper

      This is an example to ensure language detection works properly.
    MARKDOWN

    # Dialect in https://github.com/Automattic/harper/blob/833b212e8665567fa2912e6c07d7c83d394dd449/harper-core/src/word_metadata.rs#L357-L362
    lint_output = shell_output("#{bin}/harper-cli lint --dialect American test.md 2>&1")
    assert_match "test.md: No lints found", lint_output

    output = shell_output("#{bin}/harper-cli parse test.md")
    assert_equal "HeadingStart", JSON.parse(output.lines.first)["kind"]["kind"]

    assert_match "\"iteration\"", shell_output("#{bin}/harper-cli words")

    # test harper-ls
    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON
    input = "Content-Length: #{json.size}\r\n\r\n#{json}"
    output = pipe_output("#{bin}/harper-ls --stdio 2>&1", input)
    assert_match(/^Content-Length: \d+/i, output)
  end
end
