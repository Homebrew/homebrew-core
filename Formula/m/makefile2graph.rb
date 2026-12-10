class Makefile2graph < Formula
  desc "Create a graph of dependencies from GNU-Make"
  homepage "https://github.com/lindenb/makefile2graph"
  url "https://github.com/lindenb/makefile2graph/archive/refs/tags/2021.11.06.tar.gz"
  sha256 "5be8e528fa2945412357a8ef233e68fa3729639307ec1c38fd63768aad642c41"
  license "MIT"
  head "https://github.com/lindenb/makefile2graph.git", branch: "master"

  bottle do
    manifest_sha256 "465eeb1e135e1f92c50eda9d41a15576ad45b49c71c78e5c0c41c063ab66b73f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37739026b6f12b1d61fb33a854ada9659a99f7145730a03dbb2dc3f13de0113c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "237d7eac6030f575df723974c27672758a5c6613222b58eca8f607894cda5426"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f81db552d0aeb5eeed846fe79b930bf69aae6b2b9552bec55ab68db856162a10"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "19431085aae2ceefa936a5a426a0d56d30ffd2f1385723741dd8b0fba4d7b624"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "d99f194c17cf570aac2bf56cea06e6bfb319e8fbaeba1ec5c536fa04c38bedfc"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "96deab75f00bf9fa63e78af5b6623816b3a390c32adc0c4667099f3879938883"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "5eb90095c4579d7d8616732bec7f266164f7b5f7665ef15fd3272720a4577cae"
    sha256 cellar: :any_skip_relocation, sonoma:            "48a8a10a83e44b435b6d27db946fdae90dc9c1a8d92e62814b6bd5bb4bb1ecbd"
    sha256 cellar: :any_skip_relocation, ventura:           "9474d06d702c8a26fbe45928416150354d8510dcbeb948b3e3dfc937612197b8"
    sha256 cellar: :any_skip_relocation, monterey:          "6010cadf93231ec03033a5248ad53ff57b099915ec8a72aa847a9a80a401257f"
    sha256 cellar: :any_skip_relocation, big_sur:           "7018264b838135807ab0a5e062a6315cf20b8de88b8dcff3f71afa03251eb8a2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27d4553201201baa4731be6cf4dab2ffbce9f74a524bc1b6783300db9dd1a309"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "073d9b3b0eb9ff852a6f3f12aba6e3e2547d84e0d1257382b423a176df567299"
  end

  depends_on "graphviz"

  deny_network_access!

  def install
    system "make"
    system "make", "test"
    bin.install "make2graph", "makefile2graph"
    man1.install "make2graph.1", "makefile2graph.1"
    doc.install "LICENSE", "README.md", "screenshot.png"
  end

  test do
    (testpath/"Makefile").write <<~MAKE
      all: foo
      all: bar
      foo: ook
      bar: ook
      ook:
    MAKE
    system "make -Bnd >make-Bnd"
    system bin/"make2graph <make-Bnd"
    system bin/"make2graph --root <make-Bnd"
    system bin/"makefile2graph"
  end
end
