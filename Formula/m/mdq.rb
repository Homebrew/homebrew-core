class Mdq < Formula
  desc "Like jq but for Markdown"
  homepage "https://github.com/yshavit/mdq"
  url "https://github.com/yshavit/mdq/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "2af0ddfb06b8809705293d5271c99b7d520881fc26c1b5534ba90f4ef97ffd46"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/yshavit/mdq.git", branch: "main"

  bottle do
    manifest_sha256 "0c9dd5474f1887cd315c135a768eebdcfd15c638422b343910da4713c68c9c1e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5984fd89f7b92965a8921fe39405a7150982ff87487cf9c5768bb2347c33268"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0d625ae307bd413f61870a0a73bfda2532e7f5be85403b6269a4bcf395d2de2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2798da86bdb04424591a8c35c45f367a5397f68ef8d0ccba4e65b3937186aee"
    sha256 cellar: :any,                 arm64_linux:       "dc559cb534fa98e04d6e7a5f293ac716fecdbf71fed1383b97ef3414b8d93f8a"
    sha256 cellar: :any,                 x86_64_linux:      "e8c9134df5be06732e8501530c9dd29499e89098a6664bd1561a0cd77e4713b3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdq --version")

    test_file = testpath/"test.md"
    test_file.write <<~MARKDOWN
      # Sample Markdown

      ## Section 1

      - Item 1
      - Item 2

      ## Section 2

      - Item A
    MARKDOWN

    assert_equal <<~MARKDOWN, pipe_output("#{bin}/mdq '# Section 2'", test_file.read)
      ## Section 2

      - Item A
    MARKDOWN
  end
end
