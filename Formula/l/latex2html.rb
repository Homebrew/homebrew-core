class Latex2html < Formula
  desc "LaTeX-to-HTML translator"
  homepage "https://www.latex2html.org"
  url "https://github.com/latex2html/latex2html/archive/refs/tags/v2027.tar.gz"
  sha256 "9534a923529c4aa445491fdbefff0c53ea0d79aac547b04a0abd2a3d2e503b53"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "be6f78a1979b52b9930f96c405869e447e6f8a92c5f5e777b2c3be233c467fbb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c5f98be9623c45276b781aba9899c81097a099e7d387cd9e087c7f40cb18e48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c5f98be9623c45276b781aba9899c81097a099e7d387cd9e087c7f40cb18e48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c5f98be9623c45276b781aba9899c81097a099e7d387cd9e087c7f40cb18e48"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d538d7bebdd19cef94c743c88ded0843e2b4c0f4fb26dded7eef8d6eaf6b112d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d538d7bebdd19cef94c743c88ded0843e2b4c0f4fb26dded7eef8d6eaf6b112d"
  end

  depends_on "ghostscript"
  depends_on "netpbm"

  uses_from_macos "perl"

  deny_network_access!

  def install
    # TMP is used to define default runtime TMPSPACE so should use standard path
    with_env(TMP: "/tmp") do
      system "./configure", "--prefix=#{prefix}",
                            "--without-mktexlsr",
                            "--with-texpath=#{share}/texmf/tex/latex/html"
    end

    system "make", "install"
  end

  test do
    (testpath/"test.tex").write <<~'TEX'
      \documentclass{article}
      \usepackage[utf8]{inputenc}
      \title{Experimental Setup}
      \date{\today}
      \begin{document}
      \maketitle
      \end{document}
    TEX
    system bin/"latex2html", "test.tex"
    assert_match "Experimental Setup", File.read("test/test.html")
  end
end
