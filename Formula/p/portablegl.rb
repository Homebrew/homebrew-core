class Portablegl < Formula
  desc "Implementation of OpenGL 3.x-ish in clean C"
  homepage "https://github.com/rswinkle/PortableGL"
  url "https://github.com/rswinkle/PortableGL.git",
      tag:      "0.101.0",
      revision: "8dd9b247da2c8dae8b31e8a02833f56bb78a84b8"
  license "MIT"
  head "https://github.com/rswinkle/PortableGL.git", branch: "master"

  bottle do
    manifest_sha256 "42398596e5c8e7c24d5e83e8e0be44cccbdeb6d5e5abddd240f967b84b7c6d1b"
    sha256 cellar: :any_skip_relocation, all: "93cc376fab3fc5dbc505e3bce5dea8056a50e37880282a63433498410cac015a"
  end

  depends_on "sdl2-compat" => :test

  def install
    include.install "portablegl.h"
    if Hardware::CPU.arm?
      # Remove incompatible `-m64` flags from Makefiles.
      inreplace (buildpath/"testing").glob("*.make"),
                /(?<!\w)-m64\b/, "", audit_result: false
    end
    (pkgshare/"tests").install %w[glcommon media testing]
  end

  test do
    # Tests require PNG image outputs to be pixel-identical.
    # Such exactness may be broken by -march=native.
    ENV.remove_from_cflags "-march=native"

    cp_r Dir["#{pkgshare}/tests/*"], testpath
    cd "testing" do
      system "make", "run_tests", "config=release"
      assert_match(/All \d+ tests run passed/, shell_output("./run_tests"))
    end
  end
end
