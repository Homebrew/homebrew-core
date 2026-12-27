class PdfcraftCli < Formula
  desc "Headless PdfCraft CLI and MCP server to create, edit, inspect and fill PDFs"
  homepage "https://getartcraft.com/apps/pdfcraft"
  url "https://github.com/storytold/pdfcraft/archive/refs/tags/v0.23.2.tar.gz"
  sha256 "d2ddfe2f5329de2fe09cb729a03de80aa3765b89b81c132903b9851c72407541"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/pdfcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ed15ff8eb27160f729fc028b080853a7f24c2df3aa0983d143483c241a65bce1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17cba5d1705c403efdabe140c31b0553150e8fc5de769fda15d87fb5183b111b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "131e488c6deded523bc591102d6a64f5caa59cfd1856bbfc05e9c2d9b297c634"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "799a48980b165fc1711dfa40bcf55b1ce4b96380aefa9291d83deeeabe7d7c0e"
    sha256 cellar: :any,                 arm64_linux:       "8505112d1d7c45c9b640a970738bf018e426b750e411898dce3a9720d242d5e3"
    sha256 cellar: :any,                 x86_64_linux:      "96526c9e3e1bebe6050a7553df759619e8dbde0d4ace39dad6ff9c068f7faa2b"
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
