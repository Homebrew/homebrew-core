class PdfcraftCli < Formula
  desc "Headless PdfCraft CLI and MCP server to create, edit, inspect and fill PDFs"
  homepage "https://getartcraft.com/apps/pdfcraft"
  url "https://github.com/storytold/pdfcraft/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "6dcdba0ca3772fb915d064d8614a32cb5a5a252c7b663b9596545f18e725f3a8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/pdfcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c74cc6c9592942fc7c54b8e635f0154b1440f2ea9183268bcd2a7ab8ed7c4f91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a05a9563572e1743f526730b5da2dc7a610bd46fdd31ce444e4943635fe72c4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f002546255d34181987fac483d9666a516bc98e20264b73878109d27696930d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d753e6ae4fdc0ef04936f9f393aba9cd739ce8b6c735bc3db2005191000bf243"
    sha256 cellar: :any,                 arm64_linux:       "54c5043cfd466e5a4e2e128c29202905b970fdddb98930f19c0b03141b90be32"
    sha256 cellar: :any,                 x86_64_linux:      "81d82773e671b0fa0235d76862a01d42e329c241f13f5aaeeb4ba66c8247be02"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/pdfcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pdfcraft-cli --version")

    pdf = test_fixtures("test.pdf")
    system bin/"pdfcraft-cli", "edit", pdf, "--rotate", "1:90",
           "--title", "Homebrew Test", "--out", "out.pdf"

    info = JSON.parse(shell_output("#{bin}/pdfcraft-cli info out.pdf"))
    assert_equal 1, info["pages"]
    assert_equal [800.0, 500.0], info["first_page_pt"]
    assert_equal "Homebrew Test", info["title"]
  end
end
