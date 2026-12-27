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
    rebuild 1
    manifest_sha256 "2c1853cff1d22acb7daf3a3003af883c94086e5dd3168a6973a9ebec61c6acde"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37ea413e56ffe908617865fba093b886e3c0db5436ddfa08269f7944ee7afdaa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4a304903370944954b9fb2111f85cb7c33cd0fbbf375187f57a5a5eb9fc005c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dc5f7bd80d2fd481761ba73c6be426143f18a2aeb8a1b579a7c9b037961c053c"
    sha256 cellar: :any,                 arm64_linux:       "57e1390843c5210f577511c6d3e30339376c16a35de2535893eef1b01972597d"
    sha256 cellar: :any,                 x86_64_linux:      "d8b750284e272f0d181d3e68e1ede8a2275dbcb938aece7deee190576793afeb"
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
