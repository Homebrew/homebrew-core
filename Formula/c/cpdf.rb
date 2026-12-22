class Cpdf < Formula
  desc "PDF Command-line Tools"
  homepage "https://github.com/johnwhitington/cpdf-source"
  url "https://github.com/johnwhitington/cpdf-source/archive/refs/tags/v2.9.4.tar.gz"
  sha256 "36a218cc5c2117b02d7315855c028f65dcca4f40befa9e65685bdeeeaa577424"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "f851eae9fcefd55092eed86903f811021a1acd8c60f23c3fc25dde1b5b0c23b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "858bc3b61755407f5331e27a95f393db5a4c1cc334b33f4a5452752d7a322ca7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "871c626dceb7083b8cb9b6532258fd87b5d59ea3b20f00e32ae736f1dc4eef8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a338208368e7ba82e3581141beb9a86ececfb66557a2b108b3f6349208894c7"
    sha256 cellar: :any,                 arm64_linux:       "f5192eb06c427a36dbdb5336927a5549b28efa6ddf50d9a9a2178668f64e0072"
    sha256 cellar: :any,                 x86_64_linux:      "97b928f54df6b051e9051b6b0f79ee2258580ebe899381d2c43954825b7f3a6e"
  end

  depends_on "camlpdf" => :build
  depends_on "ocaml" => :build
  depends_on "ocaml-findlib" => :build

  deny_network_access!

  def install
    # For OCamlmakefile
    ENV.deparallelize

    system "make", "native-code"

    bin.install "cpdf"
    man1.install "cpdf.1"
  end

  test do
    system bin/"cpdf", "-create-pdf", "-o", "out.pdf"
    assert_match version.to_s, shell_output(bin/"cpdf")
    assert_path_exists testpath/"out.pdf"
  end
end
