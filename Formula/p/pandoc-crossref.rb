class PandocCrossref < Formula
  desc "Pandoc filter for numbering and cross-referencing"
  homepage "https://lierdakil.github.io/pandoc-crossref/"
  url "https://github.com/lierdakil/pandoc-crossref/archive/refs/tags/v0.3.27.tar.gz"
  sha256 "86ced57b55af7926f2a1dc818edf94b17ca4c32031df596392512151cb671fc5"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "38ea0f665a0cafc2b247685d1f8e8590db52888faa956623571faad93ead501b"
    sha256 cellar: :any, arm64_golden_gate: "e17b38cbfd52c47c710e5e98d354111bd0b565016e600011084c4171863741bc"
    sha256 cellar: :any, arm64_tahoe:       "79fa28f841c0083222eb25d115c81faf814dba9ee2b431aaad11ef70e013d1d2"
    sha256 cellar: :any, arm64_sequoia:     "be3f3bc83257d6f165643dbe1fca705550806186d79b4e6465c830a4001a7862"
    sha256 cellar: :any, arm64_linux:       "447be58969835e5f71d78e991b1b454083d229cdccad37d4881bad36b1a40e74"
    sha256 cellar: :any, x86_64_linux:      "9403fc8e94898722dfc3b50c6fa9e11bc5449c4d80994385572f8897e56fcf27"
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
