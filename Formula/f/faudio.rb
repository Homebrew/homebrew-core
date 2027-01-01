class Faudio < Formula
  desc "Accuracy-focused XAudio reimplementation for open platforms"
  homepage "https://fna-xna.github.io/"
  url "https://github.com/FNA-XNA/FAudio/archive/refs/tags/27.01.tar.gz"
  sha256 "5f3e597d6df6738da06d1bf4b3166a5ee085608e9c9bb4b6e8a9bea3f82cdfa9"
  license "Zlib"
  head "https://github.com/FNA-XNA/FAudio.git", branch: "master"

  bottle do
    manifest_sha256 "800386de33d8772d6a7bcd5236ded7f89926d133dec2872ec0d1424294defbe3"
    sha256 cellar: :any, arm64_golden_gate: "993f7343dd545829f9623de48ebf2177e8053ebc829fb7a7cf80689ce1a4694d"
    sha256 cellar: :any, arm64_tahoe:       "4d692e557f110f667b6e4adbe6a213fd0cf9932918ea5f38b5a6136c25780128"
    sha256 cellar: :any, arm64_sequoia:     "33def4dac7fb59ac5d52674313b95eb61f95352ea9b633c319d2722806a3f38f"
    sha256 cellar: :any, arm64_linux:       "88d38280a62051b91f9f29b6d1376966469c446732a718778d6a850a08944227"
    sha256 cellar: :any, x86_64_linux:      "f5eee6ce02fbccf3a09ca1954468d6051e2a4473a8e465b59b5f47cb7892dd61"
  end

  depends_on "cmake" => :build
  depends_on "sdl3"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <FAudio.h>
      int main(int argc, char const *argv[])
      {
        FAudio *audio;
        return FAudioCreate(&audio, 0, FAUDIO_DEFAULT_PROCESSOR);
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lFAudio", "-o", "test"
    system "./test"
  end
end
