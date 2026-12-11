class Mq < Formula
  desc "Jq-like command-line tool for markdown processing"
  homepage "https://mqlang.org/"
  url "https://github.com/harehare/mq/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "30771a06bf63b89673c7e4c7dc2f6a9e57957ec450698f80d21a08d8c6a3ab79"
  license "MIT"
  head "https://github.com/harehare/mq.git", branch: "main"

  bottle do
    manifest_sha256 "c9aae1b0d5c28791d953d0edad839e3b0f9cfea8e70b509824960b45cefbaa4a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da457e38339e72e542be108739e8c0a3c351c14ec828fd53e39196088d276afd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b3b14489c9957569ada9ca1b2fca0419b4f6f0c09b645871d41fe6d0864eabd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e276447679d669d6df7ed67ffe177f6cee7747e5f509797e38b6988000994915"
    sha256 cellar: :any,                 arm64_linux:       "5eea43e5f8ba7e45dd467b851460ef0d9c168e004a684db8690304545c36e3c1"
    sha256 cellar: :any,                 x86_64_linux:      "0310c9f169198a8ab2680cd8fd0b838daa7d20f15b89376fdf8e8d5c66f37d5a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/mq-run")
    system "cargo", "install", *std_cargo_args(path: "crates/mq-lsp")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mq --version")

    (testpath/"test.md").write("# Hello World\n\nThis is a test.")
    output = shell_output("#{bin}/mq '.h' #{testpath}/test.md")
    assert_equal "# Hello World\n", output
  end
end
