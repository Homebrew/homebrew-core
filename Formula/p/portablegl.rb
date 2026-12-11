class Portablegl < Formula
  desc "Implementation of OpenGL 3.x-ish in clean C"
  homepage "https://github.com/rswinkle/PortableGL"
  url "https://github.com/rswinkle/PortableGL.git",
      tag:      "0.101.0",
      revision: "8dd9b247da2c8dae8b31e8a02833f56bb78a84b8"
  license "MIT"
  head "https://github.com/rswinkle/PortableGL.git", branch: "master"

  bottle do
    manifest_sha256 "528ab9004183f3cb98a01d29c195b0071a9055535fd8148897b901edc184201b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ad1e3849db7c11dc7e31e8abea6642744c93cb0794a23d3368319509a0401da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ad1e3849db7c11dc7e31e8abea6642744c93cb0794a23d3368319509a0401da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ad1e3849db7c11dc7e31e8abea6642744c93cb0794a23d3368319509a0401da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ad1e3849db7c11dc7e31e8abea6642744c93cb0794a23d3368319509a0401da"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "eb62f5ee530d15919727cd5f782552841e32494bbff41e8b5b38cf3d85991d0c"
  end

  depends_on "sdl2-compat" => :test

  deny_network_access!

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
