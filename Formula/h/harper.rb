class Harper < Formula
  desc "Grammar Checker for Developers"
  homepage "https://writewithharper.com"
  url "https://github.com/Automattic/harper/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "6f2a3cf305ddeced71b560e2bf9611e03c4d8f3bed40b62e95124d3a95692fc5"
  license "Apache-2.0"
  head "https://github.com/Automattic/harper.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "869f40f4fa53d53abdeb81375ad9a64753dfc97bd1aa0736ec554ab69787a3e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3e245a69c46c40b4878f424037cc10d75f37ba029ac7d59610228abe9d8b1e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a52e6406b9c261e7392b2f9bcaf537104e55c792a29ef02a8839dfab5f30000a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "777fbfb24f9cbd946781b7ea4b043d4ae8c880e749ccde42618046fbc9a7f9eb"
    sha256 cellar: :any,                 arm64_linux:       "e4af5f677ea04eb459513201d68dca330e6a33404f4ae895dde5aa670fbdc9e9"
    sha256 cellar: :any,                 x86_64_linux:      "83f83d00fb9d84d1100551208cc77e95a64b72890363960d4995871ae959ac61"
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
