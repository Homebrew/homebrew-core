class Cadical < Formula
  desc "Clean and efficient state-of-the-art SAT solver"
  homepage "https://fmv.jku.at/cadical/"
  url "https://github.com/arminbiere/cadical/archive/refs/tags/rel-3.1.1.tar.gz"
  sha256 "dad0837f6b49d6ede0f4f50fa91df4dee3b7a217ba069a23f16304916f99cdee"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^rel[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "47509a749c98b230358354051bd40ca2bdc3f9bf04b3f9882933862070cfd237"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8ce997044d2fbfbc39f163d6282589b13074582f859b88592f9f38d73fd327a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b84e6ba290a70f89bb813cf4ec8925591cbb4776e24808ad83741876e35d2c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "43c7f4f70acf65cbfee355dcb0bbf09357e3d22cd649f6e5234673f9d14fd525"
    sha256 cellar: :any,                 arm64_linux:       "670158c0facaa161ad73b3e18a7b09d1b3ec4b92e40ac9dcd8e78e7498689598"
    sha256 cellar: :any,                 x86_64_linux:      "49e147743b7f11440b27fd8e99723f074f92b56c8d4897a1801453f565357cb6"
  end

  deny_network_access!

  def install
    args = []
    args << "-fPIC" if OS.linux?

    # No options in `std_configure_args` are supported
    system "./configure", *args
    chdir "build" do
      system "make"
      bin.install "cadical"
      lib.install "libcadical.a"
      include.install "../src/cadical.hpp"
      include.install "../src/ccadical.h"
      include.install "../src/ipasir.h"
    end
  end

  test do
    (testpath/"simple.cnf").write <<~EOS
      p cnf 3 4
      1 0
      -2 0
      -3 0
      -1 2 3 0
    EOS
    result = shell_output("#{bin}/cadical simple.cnf", 20)
    assert_match "s UNSATISFIABLE", result

    (testpath/"test.cpp").write <<~CPP
      #include <cadical.hpp>
      #include <cassert>
      int main() {
        CaDiCaL::Solver solver;
        int var = solver.declare_one_more_variable();
        solver.add(var);
        solver.add(0);
        int res = solver.solve();
        assert(res == 10);
        res = solver.val(var);
        assert(res > 0);
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-L#{lib}", "-lcadical", "-o", "test", "-std=c++11"
    system "./test"
  end
end
