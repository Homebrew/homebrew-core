class BibtexTidy < Formula
  desc "Cleaner and Formatter for BibTeX files"
  homepage "https://flamingtempura.github.io/bibtex-tidy/"
  url "https://registry.npmjs.org/bibtex-tidy/-/bibtex-tidy-1.16.1.tgz"
  sha256 "a7a4b6d1984e8dd0002759ecf26113d49e24ab220b30cfb815e89f9af77f1b73"
  license "MIT"

  bottle do
    manifest_sha256 "7b5e9d3cfa4360106dd54d92486d0ad9b174feaa23e4c637655fc616130d9676"
    sha256 cellar: :any_skip_relocation, all: "d6a36a0bc874cfa2e3c9fd7ed18805e95fc80d17cd6f433dab34815989e3048b"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    test_file = testpath/"test.bib"
    test_file.write <<~BIBTEX
      @article{example,
        author = {Author},
        title = {Title},
        year = {2024}
      }
    BIBTEX

    output = shell_output("#{bin}/bibtex-tidy #{test_file}")
    assert_match "Done. Successfully tidied 1 entries.", output
  end
end
