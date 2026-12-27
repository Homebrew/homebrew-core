class Ly < Formula
  desc "Parse, manipulate or create documents in LilyPond format"
  homepage "https://github.com/frescobaldi/python-ly"
  url "https://files.pythonhosted.org/packages/94/a2/c21c90a3790612521feca435e1019eae6edc6a15084aab91b13b47a7486c/python_ly-0.9.10.tar.gz"
  sha256 "18ef058b4d0fa235768b6669041174370f553d6c84eb7a4495f95bb315e0f18a"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "e1813ef6de8d689455595ed204a78c587512b3830c33bab26b460e4625f42db8"
    sha256 cellar: :any_skip_relocation, all: "a4f02d279fae6f0d686483f12c2f106bb40d2047bbf5760449a0e4790f6202b5"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    system python3, "-m", "pip", "install", *std_pip_args(build_isolation: true), "."
  end

  test do
    (testpath/"test.ly").write "\\relative { c' d e f g a b c }"
    output = shell_output("#{bin}/ly 'transpose c d' #{testpath}/test.ly")
    assert_equal "\\relative { d' e fis g a b cis d }", output

    system python3, "-c", "import ly"
  end
end
