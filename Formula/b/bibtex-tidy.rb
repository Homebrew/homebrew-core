class BibtexTidy < Formula
  desc "Cleaner and Formatter for BibTeX files"
  homepage "https://flamingtempura.github.io/bibtex-tidy/"
  url "https://registry.npmjs.org/bibtex-tidy/-/bibtex-tidy-1.16.1.tgz"
  sha256 "a7a4b6d1984e8dd0002759ecf26113d49e24ab220b30cfb815e89f9af77f1b73"
  license "MIT"

  bottle do
    manifest_sha256 "2174f90e8970a27cba3f3e77f1afe573eb9fd37f3d667f04a598630a16e647b1"
    sha256 cellar: :any_skip_relocation, all: "30739678d50a622455a348c07eb51e51e2815c4ca6f6af81fc8f008851eb256e"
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
