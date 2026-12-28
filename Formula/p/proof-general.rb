class ProofGeneral < Formula
  desc "Emacs-based generic interface for theorem provers"
  homepage "https://proofgeneral.github.io"
  url "https://github.com/ProofGeneral/PG/archive/refs/tags/v4.5.tar.gz"
  sha256 "b408ab943cfbfe4fcb0d3322f079f41e2a2d29b50cf0cc704fbb4d5e6c26e3a2"
  license "GPL-3.0-or-later"
  head "https://github.com/ProofGeneral/PG.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "ba586686a5517d286e8fa9fae6f1e9f5d63f9829640555fd4526793b7def46a3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "442cead6b758711dd6705fa876978529d381b5d779078775af60536ae72cfc01"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "442cead6b758711dd6705fa876978529d381b5d779078775af60536ae72cfc01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "442cead6b758711dd6705fa876978529d381b5d779078775af60536ae72cfc01"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f2b5beed14128f9d29790b7e1176c8b595cc655b0f74c7c8aeaac4c22acb1b2d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f2b5beed14128f9d29790b7e1176c8b595cc655b0f74c7c8aeaac4c22acb1b2d"
  end

  depends_on "texi2html" => :build
  depends_on "texinfo" => :build
  depends_on "emacs"

  deny_network_access!

  def install
    ENV.deparallelize # Otherwise lisp compilation can result in 0-byte files

    args = %W[
      PREFIX=#{prefix}
      DEST_PREFIX=#{prefix}
      ELISPP=share/emacs/site-lisp/proof-general
      ELISP_START=#{elisp}/site-start.d
      EMACS=#{which "emacs"}
    ]

    system "make", "install", *args

    cd "doc" do
      system "make", "info", "html"
    end
    man1.install "doc/proofgeneral.1"
    info.install "doc/ProofGeneral.info", "doc/PG-adapting.info"
    doc.install "doc/ProofGeneral_html", "doc/PG-adapting_html"
  end

  def caveats
    <<~EOS
      HTML documentation is available in: #{HOMEBREW_PREFIX}/share/doc/proof-general
    EOS
  end

  test do
    system bin/"coqtags", "--help"
  end
end
