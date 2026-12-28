class Agrum < Formula
  desc "C++ Library for Probabilistic Graphical Models"
  homepage "https://pyagrum.gitlab.io/agrum/"
  url "https://gitlab.com/agrumery/aGrUM/-/archive/3.5.1/aGrUM-3.5.1.tar.bz2"
  sha256 "fb2e0fca69cdbf65bfe155954543533d707cfbe78ae127361f6e2f7e880f1ebc"
  license "LGPL-3.0-or-later"
  head "https://gitlab.com/agrumery/aGrUM.git", branch: "master"

  bottle do
    manifest_sha256 "acf881232d38410b4a31769fddb3701b070eb907e217cbed78b2977a51ea62ea"
    sha256 cellar: :any, arm64_golden_gate: "a9aed34e7683996335b72111324b5c94cd138e5cbf37e054f6e8094783d11d67"
    sha256 cellar: :any, arm64_tahoe:       "540e71ea0d045334e24c2eed3fce538d2d00ea5043e56b4c99172cc7a240709b"
    sha256 cellar: :any, arm64_sequoia:     "95b8bcd576fa27b9378928a33d906c0071824570a42552200cb54320430d457f"
    sha256 cellar: :any, arm64_linux:       "5cd8ca76a452d46a1f9215087432a4ca886abcf4399c7b7673cb16034b181667"
    sha256 cellar: :any, x86_64_linux:      "28c7230cc00d23f8cd9b61879909b23f923556488a092e3a3fa7fd7cea7066b5"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_UNITY_BUILD=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <agrum/BN/BayesNet.h>
      #include <agrum/BN/inference/lazyPropagation.h>
      #include <iostream>
      int main() {
        auto bn = gum::BayesNet<float>();
        auto a = bn.add(gum::LabelizedVariable("A", "", 2));
        auto b = bn.add(gum::LabelizedVariable("B", "", 2));
        bn.addArc(a, b);
        bn.cpt(a).fillWith({0.3f, 0.7f});
        bn.cpt(b).fillWith({0.9f, 0.1f, 0.2f, 0.8f});
        gum::LazyPropagation<float> inf(&bn);
        inf.makeInference();
        std::cout << inf.posterior(b) << std::endl;
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++20", "test.cpp",
           "-I#{include}", "-L#{lib}", "-lagrumBN", "-lagrumBASE",
           "-Wl,-rpath,#{lib}", "-o", "test"
    output = shell_output("./test")
    assert_match "0.41", output
    assert_match "0.59", output
  end
end
