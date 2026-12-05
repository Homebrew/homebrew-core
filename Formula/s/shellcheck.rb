class Shellcheck < Formula
  desc "Static analysis and lint tool, for (ba)sh scripts"
  homepage "https://www.shellcheck.net/"
  url "https://github.com/koalaman/shellcheck/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "613e86f171ea29e9078e0503c7a97e0059fec6f9d77f10e314d7c7aea81dac2a"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/koalaman/shellcheck.git", branch: "master"

  bottle do
    manifest_sha256 "8687410cf1da4f8c531f3ac9c68a9cfa99753cb1f41b5d74cad4bd882bd3c95f"
    sha256 cellar: :any, arm64_golden_gate: "331c9a6569e280efe67a1af425c8d7fb2aad24d4a15ee2d485e640b3c9b7eef3"
    sha256 cellar: :any, arm64_tahoe:       "f4bb7b15eea98c898c7d24c4b5fc5ae761051a78c19536329680098a0289a630"
    sha256 cellar: :any, arm64_sequoia:     "13e470091ae07c804f7ac0dcfcea8045df825d06d3873f16ba1d654df48e4065"
    sha256 cellar: :any, arm64_linux:       "87d8960b71213bb53c2bc2e6af1c8ec85594f1f3251ed8143cab5d55b51b77b7"
    sha256 cellar: :any, x86_64_linux:      "7a4797d7b63302c66f30861ba87c3a084521a4e57fe3c6c5adcf4228c4bac8fd"
  end

  depends_on "cabal-install" => [:build, :no_linkage]
  depends_on "ghc" => [:build, :no_linkage]
  depends_on "pandoc" => [:build, :no_linkage]
  depends_on "gmp"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
    system "./manpage"
    man1.install "shellcheck.1"
  end

  test do
    sh = testpath/"test.sh"
    sh.write <<~SH
      for f in $(ls *.wav)
      do
        echo "$f"
      done
    SH
    assert_match "[SC2045]", shell_output("#{bin}/shellcheck -f gcc #{sh}", 1)
  end
end
