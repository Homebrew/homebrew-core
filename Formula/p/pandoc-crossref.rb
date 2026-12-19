class PandocCrossref < Formula
  desc "Pandoc filter for numbering and cross-referencing"
  homepage "https://lierdakil.github.io/pandoc-crossref/"
  url "https://github.com/lierdakil/pandoc-crossref/archive/refs/tags/v0.3.26b.tar.gz"
  version "0.3.26b"
  sha256 "c4f3cba662ab5e66a0f3081ac88ecc03b4eda9e2319a4afda1a77fae20392b47"
  license "GPL-2.0-or-later"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "c37d05384cce25b7e902dff670735a32d64b275a1801f973c67daa58236e45f8"
    sha256 cellar: :any, arm64_golden_gate: "6d374f4d785839a54fe5e81daa18dd1d73e99fd41206ff4a1f7a1d4f617b4803"
    sha256 cellar: :any, arm64_tahoe:       "ede93a83c11cb83bd7229a848a67ac7339f4f81052571063bb5d80874638f511"
    sha256 cellar: :any, arm64_sequoia:     "7e8f9e26605484b7a0b88e4f95b027f917929baab0471a4e3ded6211d26a08ce"
    sha256 cellar: :any, arm64_linux:       "d6e415681fb6f2377048e8936e74989828cdebe840aec4bfd19c74fe50a3f260"
    sha256 cellar: :any, x86_64_linux:      "29e5d44f437f4fbc05117cc4ffea523e96109d3b52481f4e9cbff0e273804dcf"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"
  depends_on "pandoc"

  uses_from_macos "unzip" => :build
  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Support pandoc 3.15
  patch do
    url "https://github.com/lierdakil/pandoc-crossref/commit/4f431d2578a8b7cba649d6bdc00ede6ad040ebe0.patch?full_index=1"
    sha256 "43d8e5d791bdecf5b309e89b00812a954cb644cbb1835de1d4584048be20890b"
    type :unofficial
    resolves "https://github.com/lierdakil/pandoc-crossref/pull/522"
  end

  deny_network_access!

  def fetch
    rm("cabal.project.freeze")
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    (testpath/"hello.md").write <<~MARKDOWN
      Demo for pandoc-crossref.
      See equation @eq:eqn1 for cross-referencing.
      Display equations are labelled and numbered

      $$ P_i(x) = \\sum_i a_i x^i $$ {#eq:eqn1}
    MARKDOWN
    output = shell_output("#{formula_opt_bin("pandoc")}/pandoc -F #{bin}/pandoc-crossref -o out.html hello.md 2>&1")
    assert_match "∑", (testpath/"out.html").read
    refute_match "WARNING: pandoc-crossref was compiled", output
  end
end
