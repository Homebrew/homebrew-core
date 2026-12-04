class Agrum < Formula
  desc "C++ Library for Probabilistic Graphical Models"
  homepage "https://pyagrum.gitlab.io/agrum/"
  url "https://gitlab.com/agrumery/aGrUM/-/archive/3.5.0/aGrUM-3.5.0.tar.bz2"
  sha256 "4f28e25cd2058d9d946ce1c9467f5f9119225a571c30c7c1550f3c9425ca2d7e"
  license "LGPL-3.0-or-later"
  head "https://gitlab.com/agrumery/aGrUM.git", branch: "master"

  bottle do
    manifest_sha256 "67e7b2c5b884374a1c84ef967b0a48d199e6f42f454616f11eab177547babfda"
    sha256 cellar: :any, arm64_golden_gate: "11b568ee0bc737e2020a22dd65d224fa709f76011030b9e347530885abc5a71e"
    sha256 cellar: :any, arm64_tahoe:       "698aa773ea1e37ce2d0cfa6565b2435684304bc47a1c9a717ae29115689ab0ce"
    sha256 cellar: :any, arm64_sequoia:     "17933872236ed4c98a6809caaa06dcf97a3ec59b63115e9bf0a271ceeb51bbc9"
    sha256 cellar: :any, arm64_linux:       "620c3f39bdd6796fba324a82f3ab39df2bde929b93a6aa74e470a39f5ada50f0"
    sha256 cellar: :any, x86_64_linux:      "733e21013deee3f33e2bfa615f5e9a5ab6289c6f455b394ddb92fdba152297b6"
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
