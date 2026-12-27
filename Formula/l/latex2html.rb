class Latex2html < Formula
  desc "LaTeX-to-HTML translator"
  homepage "https://www.latex2html.org"
  url "https://github.com/latex2html/latex2html/archive/refs/tags/v2026.tar.gz"
  sha256 "f91c0c9bc8dbcadbba883f912f9d1cd2382b563fd754456488a95c120f24331e"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)*)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "8df864fcafbeab247a19d527598aa4b90055ec7a3cacfc0fb87c4c503e187924"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33bf609e0332a7c2e7a7f6fb25177999f8c63a2e80246484d0b2be4e3cba46f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33bf609e0332a7c2e7a7f6fb25177999f8c63a2e80246484d0b2be4e3cba46f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33bf609e0332a7c2e7a7f6fb25177999f8c63a2e80246484d0b2be4e3cba46f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6ca8cd0fc2131226578986fb462cf8c4c4889d6990d6467fe1056c846e92926f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6ca8cd0fc2131226578986fb462cf8c4c4889d6990d6467fe1056c846e92926f"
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

    # Avoid writing non-reproducible buildpath to installed files
    inreplace "cfgcache.pm",
              "$cfg{'srcdir'} = q'#{buildpath}';",
              "$cfg{'srcdir'} = q'.';"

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
