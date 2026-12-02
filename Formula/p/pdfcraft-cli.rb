class PdfcraftCli < Formula
  desc "Headless PdfCraft CLI and MCP server to create, edit, inspect and fill PDFs"
  homepage "https://getartcraft.com/apps/pdfcraft"
  url "https://github.com/storytold/pdfcraft/archive/refs/tags/v0.23.1.tar.gz"
  sha256 "34e3c696760da5945b96a1397bf3b920546deff10880ee33e09efd465620017a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/pdfcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "145ab7d1f5433ef3e1022ed1d0503b2e07a9aa9bfb7cf8ba00c896d4950b56e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0655fd54e75a833dd5d33f30b96edb5a54950abe9139ec556ae53016af4a24be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24234e35f922e6200e232a58f95a6491e2867820f067608a6086d22bafc189ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "07239a2b2f85471d62515c7de92b962ecc034d96a2df549b34357a9d4a85a1cf"
    sha256 cellar: :any,                 arm64_linux:       "b3f82c27fc44290503f459e0f9d18e7ca11b765d07a634c0dc3f80beb6f9eed5"
    sha256 cellar: :any,                 x86_64_linux:      "ecddfff4ad6daad72fa7462c605a6c77adac5ae7876b0a6bf9a611e32fedafcb"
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
